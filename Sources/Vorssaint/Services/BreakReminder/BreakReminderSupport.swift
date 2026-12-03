// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// The decisions behind Break reminder, kept free of AppKit, CoreAudio and
/// timers so they can be tested with a clock and an idle reading passed in.
///
/// The schedule counts only time someone is actually at the Mac. Time away
/// from the keyboard at least as long as a break IS that break, so nobody is
/// asked to rest right after coming back from one. A break that falls due
/// while the Mac is busy (a call, a full-screen video) waits, without
/// stacking, until it has been free for a short grace period.
enum BreakReminderSupport {
    /// The mark breaks carry in the island, the pill and the panel.
    static let symbol = "eyes"

    enum Kind: String, Equatable {
        /// A short look into the distance, the 20-20-20 kind.
        case micro
        /// A longer rest away from the screen.
        case long
    }

    /// How a break shows itself. Every style leaves the keyboard and the
    /// frontmost app alone; none of them takes focus or plays a sound.
    enum Style: String, CaseIterable {
        /// A countdown in the Dynamic Island, or the pill where the island is off.
        case island
        /// A small floating pill near the top of the screen in use.
        case pill
        /// The pill over a soft dimming of every display, which clicks pass through.
        case dim

        static func sanitized(_ rawValue: String?) -> Style {
            rawValue.flatMap(Style.init(rawValue:)) ?? .island
        }
    }

    struct Settings: Equatable {
        var microInterval: TimeInterval = 20 * 60
        var microLength: TimeInterval = 20
        var longEnabled = true
        var longInterval: TimeInterval = 60 * 60
        var longLength: TimeInterval = 5 * 60
        /// How long the Mac must have been free of a busy reason before a
        /// held break shows.
        var grace: TimeInterval = 30
    }

    /// Choices offered in Settings, in minutes or seconds as labelled. Read
    /// values outside these lists fall back to the defaults.
    /// The Developer build also offers one minute and five seconds, so the
    /// whole cycle can be tried by hand without waiting twenty minutes.
    #if VORSSAINT_DEVELOPMENT
    static let microIntervalMinutes = [1, 10, 15, 20, 25, 30, 45, 60]
    static let microLengthSeconds = [5, 10, 20, 30, 45, 60]
    static let longIntervalMinutes = [3, 45, 50, 60, 75, 90, 120]
    static let longLengthMinutes = [1, 2, 3, 5, 10, 15]
    #else
    static let microIntervalMinutes = [10, 15, 20, 25, 30, 45, 60]
    static let microLengthSeconds = [10, 20, 30, 45, 60]
    static let longIntervalMinutes = [45, 50, 60, 75, 90, 120]
    static let longLengthMinutes = [2, 3, 5, 10, 15]
    #endif

    /// Settings as saved, each value held to the offered choices.
    static func settings(microInterval: Int, microLength: Int, longEnabled: Bool,
                         longInterval: Int, longLength: Int) -> Settings {
        Settings(microInterval: TimeInterval(sanitized(microInterval, in: microIntervalMinutes, fallback: 20) * 60),
                 microLength: TimeInterval(sanitized(microLength, in: microLengthSeconds, fallback: 20)),
                 longEnabled: longEnabled,
                 longInterval: TimeInterval(sanitized(longInterval, in: longIntervalMinutes, fallback: 60) * 60),
                 longLength: TimeInterval(sanitized(longLength, in: longLengthMinutes, fallback: 5) * 60))
    }
    /// Snooze and the short pause are fixed, as other reminders keep them.
    static let snoozeLength: TimeInterval = 5 * 60
    static let shortPauseLength: TimeInterval = 60 * 60

    static func sanitized(_ value: Int, in allowed: [Int], fallback: Int) -> Int {
        allowed.contains(value) ? value : fallback
    }

    /// No input for this long, or for the break's own length if that is
    /// longer, counts as a break taken. A shorter pause is reading, thinking
    /// or watching: still time looking at the screen. Taking a 20 second
    /// pause as the 20 second break would restart the count all day long.
    /// Break apps such as Stretchly treat a few minutes of inactivity as a
    /// natural break in the same way.
    static let naturalBreakMinimum: TimeInterval = 2 * 60

    /// Power assertion types an app takes to keep the display on while it
    /// plays video, presents or holds a call. Others, such as keeping the
    /// system awake for a download, say nothing about the screen.
    static let displayAwakeAssertionTypes: Set<String> = ["PreventUserIdleDisplaySleep", "NoDisplaySleepAssertion"]

    /// Whether another app keeps the display awake. Full screen alone is how
    /// many people work; full screen while something keeps the display on is
    /// a film, a presentation or a call, which a break should not interrupt.
    /// Vorssaint's own assertions (Keep Awake) never count.
    static func anotherAppKeepsDisplayAwake(_ assertions: [(pid: Int32, type: String)], ownPID: Int32) -> Bool {
        assertions.contains { $0.pid != ownPID && displayAwakeAssertionTypes.contains($0.type) }
    }

    /// The sound saved for a break, or nil for none: an empty name, or one
    /// this Mac no longer has, plays nothing rather than a surprise.
    static func soundName(stored: String?, available: [String]) -> String? {
        guard let stored, !stored.isEmpty, available.contains(stored) else { return nil }
        return stored
    }

    /// The start of the next day in `calendar`, for "Pause until tomorrow".
    static func startOfTomorrow(after now: Date, calendar: Calendar = .current) -> Date {
        let today = calendar.startOfDay(for: now)
        return calendar.date(byAdding: .day, value: 1, to: today) ?? now.addingTimeInterval(24 * 60 * 60)
    }

    /// A break on screen: what it is and when it ends.
    struct ActiveBreak: Equatable {
        let kind: Kind
        let start: Date
        let end: Date

        func remaining(at now: Date) -> TimeInterval { max(0, end.timeIntervalSince(now)) }
    }

    /// What the service should do after a reading.
    enum Event: Equatable {
        case started(ActiveBreak)
        /// `completed` is false when the break was skipped or cut short by a pause.
        case ended(Kind, completed: Bool)
    }

    /// The schedule itself. Every input carries its own time, so tests can
    /// drive it through hours in a few lines.
    struct Schedule: Equatable {
        var settings: Settings
        /// Active time since the last break of each kind.
        private(set) var sinceMicro: TimeInterval = 0
        private(set) var sinceLong: TimeInterval = 0
        /// A break that fell due and has not been shown yet.
        private(set) var due: Kind?
        private(set) var active: ActiveBreak?
        /// Snooze holds a due break until then.
        private(set) var snoozedUntil: Date?
        /// A pause holds everything, counting included, until then.
        private(set) var pausedUntil: Date?
        /// When the last busy reason cleared; a held break waits out the grace from there.
        private(set) var freeSince: Date?
        private(set) var lastReading: Date?
        /// Set while the Mac sleeps or the screen is locked.
        private(set) var awaySince: Date?

        init(settings: Settings, pausedUntil: Date? = nil) {
            self.settings = settings
            self.pausedUntil = pausedUntil
        }

        var isPaused: Bool { pausedUntil != nil }

        /// Active time left before the next break of `kind`, ignoring holds.
        func remaining(until kind: Kind) -> TimeInterval {
            switch kind {
            case .micro: return max(0, settings.microInterval - sinceMicro)
            case .long: return settings.longEnabled ? max(0, settings.longInterval - sinceLong) : .infinity
            }
        }

        /// The idle time that stands for a break of `kind`.
        func naturalBreak(_ kind: Kind) -> TimeInterval {
            max(kind == .long ? settings.longLength : settings.microLength, BreakReminderSupport.naturalBreakMinimum)
        }

        /// The kind that comes first; a long break due at the same time covers the short one.
        var nextKind: Kind {
            settings.longEnabled && remaining(until: .long) <= remaining(until: .micro) ? .long : .micro
        }

        /// One reading of the Mac. `idle` is how long since the last input;
        /// `busy` is whether a call, the camera or a full-screen app should
        /// hold a break back right now.
        mutating func read(at now: Date, idle: TimeInterval, busy: Bool) -> [Event] {
            var events: [Event] = []
            defer { lastReading = now }
            if let pausedUntil {
                guard now >= pausedUntil else { return events }
                self.pausedUntil = nil
                restart()
            }
            guard awaySince == nil else { return events }

            // Readings can come late (a background app's timers are
            // coalesced), so the whole step counts; sleep and lock are
            // announced separately and never reach here.
            let step = lastReading.map { now.timeIntervalSince($0) } ?? 0
            if step > 0, active == nil, idle < naturalBreak(.micro) {
                // Time during a break belongs to the break, and a stretch
                // away belongs to no one.
                sinceMicro += step
                sinceLong += step
            }
            // Resting without being asked counts as the break.
            if idle >= naturalBreak(.micro) { rested(for: idle, natural: true) }

            if let active, now >= active.end {
                self.active = nil
                events.append(.ended(active.kind, completed: true))
                reset(after: active.kind)
            }

            if active == nil {
                if settings.longEnabled && sinceLong >= settings.longInterval {
                    due = .long
                } else if due == nil && sinceMicro >= settings.microInterval {
                    due = .micro
                }
            }

            if busy {
                freeSince = nil
                if due != nil { heldByBusy = true }
            } else if freeSince == nil {
                freeSince = now
            }
            if let snoozedUntil, now >= snoozedUntil { self.snoozedUntil = nil }

            if let kind = due, active == nil, snoozedUntil == nil, let freeSince,
               !heldByBusy || now.timeIntervalSince(freeSince) >= settings.grace {
                let length = kind == .long ? settings.longLength : settings.microLength
                let started = ActiveBreak(kind: kind, start: now, end: now.addingTimeInterval(length))
                active = started
                due = nil
                heldByBusy = false
                events.append(.started(started))
            }
            return events
        }

        /// A break that falls due while the Mac is free shows at once; one
        /// held back by a call or a full-screen app waits out the grace
        /// period after it ends, so it does not land on the hang-up.
        private var heldByBusy = false

        /// When the next reading matters, given steady use: the next break
        /// falling due, a snooze or pause running out, the break on screen
        /// ending, or the grace after a busy spell. Idle is read on the
        /// regular interval regardless, so this only ever shortens it.
        func nextDeadline(after now: Date) -> Date? {
            if let pausedUntil { return pausedUntil }
            var candidates: [Date] = []
            if let active { candidates.append(active.end) }
            if let snoozedUntil { candidates.append(snoozedUntil) }
            if due != nil, heldByBusy, let freeSince { candidates.append(freeSince.addingTimeInterval(settings.grace)) }
            if active == nil, due == nil {
                candidates.append(now.addingTimeInterval(min(remaining(until: .micro), remaining(until: .long))))
            }
            return candidates.min()
        }

        // MARK: User choices

        /// Starts a short break now, whatever the count says, to show how
        /// breaks look. The count starts over afterwards as for any break.
        mutating func preview(at now: Date) -> [Event] {
            var events: [Event] = []
            if let active {
                self.active = nil
                events.append(.ended(active.kind, completed: false))
            }
            let started = ActiveBreak(kind: .micro, start: now, end: now.addingTimeInterval(settings.microLength))
            active = started
            due = nil
            events.append(.started(started))
            return events
        }

        /// Ends the break on screen, or drops the one waiting, and starts the
        /// next stretch as though it had been taken. No penalty, no record kept here.
        mutating func skip(at now: Date) -> [Event] {
            var events: [Event] = []
            if let active {
                self.active = nil
                events.append(.ended(active.kind, completed: false))
                reset(after: active.kind)
            } else if let due {
                reset(after: due)
            } else {
                reset(after: nextKind)
            }
            self.due = nil
            heldByBusy = false
            snoozedUntil = nil
            return events
        }

        /// Puts the break on screen, or the next one, five minutes off.
        mutating func snooze(at now: Date) -> [Event] {
            var events: [Event] = []
            if let active {
                self.active = nil
                due = active.kind
                events.append(.ended(active.kind, completed: false))
            } else if due == nil {
                due = nextKind
            }
            snoozedUntil = now.addingTimeInterval(BreakReminderSupport.snoozeLength)
            return events
        }

        mutating func pause(until date: Date) -> [Event] {
            var events: [Event] = []
            if let active {
                self.active = nil
                events.append(.ended(active.kind, completed: false))
            }
            pausedUntil = date
            restart()
            return events
        }

        mutating func resume(at now: Date) {
            guard pausedUntil != nil else { return }
            pausedUntil = nil
            restart()
            lastReading = now
        }

        // MARK: Sleep and lock

        mutating func awayBegan(at now: Date) -> [Event] {
            guard awaySince == nil else { return [] }
            awaySince = now
            var events: [Event] = []
            // A break on screen when the Mac locks is over: the screen is out of sight.
            if let active {
                self.active = nil
                events.append(.ended(active.kind, completed: true))
                reset(after: active.kind)
            }
            return events
        }

        mutating func awayEnded(at now: Date) -> [Event] {
            guard let since = awaySince else { return [] }
            awaySince = nil
            lastReading = now
            freeSince = now
            // The screen was out of sight the whole time, so the break's own
            // length is enough.
            rested(for: now.timeIntervalSince(since), natural: false)
            return []
        }

        // MARK: Bookkeeping

        /// Rest that covers a break's length counts as that break.
        private mutating func rested(for duration: TimeInterval, natural: Bool) {
            let long = natural ? naturalBreak(.long) : settings.longLength
            let micro = natural ? naturalBreak(.micro) : settings.microLength
            if settings.longEnabled && duration >= long {
                reset(after: .long)
                due = nil
            } else if duration >= micro {
                reset(after: .micro)
                if due == .micro { due = nil }
            }
            if due == nil, active == nil {
                heldByBusy = false
                snoozedUntil = nil
            }
        }

        /// A long break also stands for the short one.
        private mutating func reset(after kind: Kind) {
            sinceMicro = 0
            if kind == .long { sinceLong = 0 }
        }

        private mutating func restart() {
            sinceMicro = 0
            sinceLong = 0
            due = nil
            snoozedUntil = nil
            heldByBusy = false
            freeSince = nil
        }
    }
}
