// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// Break reminder's schedule, driven by a hand-held clock: only time at the
/// Mac counts, rest taken unasked is the break, a busy Mac holds a break
/// without stacking it, and nothing the user chooses is held against them.
enum BreakReminderTests {
    private typealias Support = BreakReminderSupport

    /// A Mac in steady use, read every `step` seconds.
    private struct Clock {
        var schedule: Support.Schedule
        var now = Date(timeIntervalSinceReferenceDate: 0)
        var events: [Support.Event] = []

        init(_ settings: Support.Settings = Support.Settings()) {
            schedule = Support.Schedule(settings: settings)
            events += schedule.read(at: now, idle: 0, busy: false)
        }

        mutating func use(for seconds: TimeInterval, step: TimeInterval = 10, idle: TimeInterval = 0,
                          busy: Bool = false) {
            var left = seconds
            while left > 0 {
                let tick = min(step, left)
                now = now.addingTimeInterval(tick)
                left -= tick
                events += schedule.read(at: now, idle: idle, busy: busy)
            }
        }

        var started: [Support.ActiveBreak] {
            events.compactMap { if case .started(let active) = $0 { return active } else { return nil } }
        }
    }

    static func run(_ suite: TestSuite) {
        schedule(suite)
        idle(suite)
        busy(suite)
        choices(suite)
        away(suite)
        fullscreenMedia(suite)
        sanitizing(suite)
    }

    /// Working in full screen is not a reason to wait; a film, a
    /// presentation or a call (another app keeping the display on) is.
    private static func fullscreenMedia(_ suite: TestSuite) {
        let own: Int32 = 100
        suite.expect(!Support.anotherAppKeepsDisplayAwake([], ownPID: own),
                     "full screen with nothing keeping the display on does not hold breaks")
        suite.expect(!Support.anotherAppKeepsDisplayAwake([(pid: 7, type: "NoIdleSleepAssertion"),
                                                          (pid: 8, type: "PreventUserIdleSystemSleep")], ownPID: own),
                     "keeping only the system awake (downloads, Electron apps) does not hold breaks")
        suite.expect(Support.anotherAppKeepsDisplayAwake([(pid: 9, type: "PreventUserIdleDisplaySleep")], ownPID: own)
                        && Support.anotherAppKeepsDisplayAwake([(pid: 9, type: "NoDisplaySleepAssertion")], ownPID: own),
                     "an app keeping the display on (video, presentation, call) holds breaks")
        suite.expect(!Support.anotherAppKeepsDisplayAwake([(pid: own, type: "PreventUserIdleDisplaySleep")], ownPID: own),
                     "Vorssaint's own Keep Awake never holds its breaks")
    }

    private static func schedule(_ suite: TestSuite) {
        var clock = Clock()
        clock.use(for: 19 * 60 + 50)
        suite.expect(clock.started.isEmpty, "no break before twenty minutes of use")
        clock.use(for: 10)
        suite.expect(clock.started.map(\.kind) == [.micro]
                        && clock.started.first.map { $0.end.timeIntervalSince($0.start) } == 20,
                     "a 20 second break starts at twenty minutes")
        clock.use(for: 20)
        suite.expect(clock.events.last == .ended(.micro, completed: true) && clock.schedule.active == nil,
                     "the break ends by itself after its length")
        suite.expect(clock.schedule.remaining(until: .micro) == 20 * 60,
                     "the next stretch starts from zero after a break")

        var long = Clock()
        // Past the long break's five minutes, so it has ended.
        long.use(for: 60 * 60 + 120 + 5 * 60)
        suite.expect(long.started.map(\.kind) == [.micro, .micro, .long],
                     "at sixty minutes the long break shows instead of the third short one")
        suite.expect(long.schedule.remaining(until: .micro) > 18 * 60,
                     "a long break also stands for the short one")

        var noLong = Clock(Support.Settings(longEnabled: false))
        noLong.use(for: 61 * 60)
        suite.expect(!noLong.started.contains { $0.kind == .long }, "long breaks can be switched off")

        var tiny = Clock(Support.Settings(microInterval: 60, microLength: 5, longEnabled: false))
        tiny.use(for: 60, step: 1)
        suite.expect(tiny.started.count == 1, "a one minute / five second schedule works for testing")
    }

    private static func idle(_ suite: TestSuite) {
        var clock = Clock()
        clock.use(for: 15 * 60)
        clock.use(for: 30, idle: 130)
        suite.expect(clock.schedule.remaining(until: .micro) == 20 * 60,
                     "two minutes away from the keyboard counts as a short break")
        suite.expect(clock.schedule.remaining(until: .long) < 50 * 60,
                     "but not as a long one")

        var reading = Clock()
        reading.use(for: 10 * 60, idle: 15)
        suite.expect(reading.schedule.remaining(until: .micro) == 10 * 60,
                     "reading without touching the keyboard still counts as time at the screen")

        // The reported bug: pauses as long as the break itself restarted the
        // count all day, so the panel kept saying 20 minutes.
        var pauses = Clock()
        for _ in 0..<10 {
            pauses.use(for: 60)
            pauses.use(for: 60, idle: 90)
        }
        suite.expect(pauses.schedule.remaining(until: .micro) == 0 && pauses.started.count == 1,
                     "pauses of a minute or so without input keep counting towards the break")

        var lunch = Clock()
        lunch.use(for: 50 * 60)
        lunch.use(for: 6 * 60, step: 60, idle: 400)
        suite.expect(lunch.schedule.remaining(until: .long) == 60 * 60 && lunch.started.allSatisfy { $0.kind == .micro },
                     "coming back from a rest longer than a long break restarts both")

        var late = Clock()
        late.use(for: 15 * 60)
        late.use(for: 180, step: 180)
        suite.expect(late.schedule.remaining(until: .micro) == 2 * 60,
                     "a reading that comes late while the Mac is in use still counts the whole stretch")

        var gap = Clock()
        gap.use(for: 19 * 60)
        gap.use(for: 600, step: 600, idle: 600)
        suite.expect(gap.started.isEmpty && gap.schedule.remaining(until: .long) == 60 * 60,
                     "a late reading that finds the Mac idle counts as time away")
    }

    private static func busy(_ suite: TestSuite) {
        var call = Clock()
        call.use(for: 19 * 60 + 50)
        call.use(for: 10 * 60, busy: true)
        suite.expect(call.started.isEmpty, "no break while the Mac is busy")
        suite.expect(call.schedule.due == .micro, "the break waits instead of being dropped")
        call.use(for: 20)
        suite.expect(call.started.isEmpty, "the break does not land on the hang-up")
        call.use(for: 20)
        suite.expect(call.started.map(\.kind) == [.micro],
                     "it shows once the Mac has been free for the grace period, once")

        var longCall = Clock()
        longCall.use(for: 19 * 60 + 50)
        longCall.use(for: 50 * 60, busy: true)
        longCall.use(for: 60)
        suite.expect(longCall.started.map(\.kind) == [.long],
                     "breaks missed during a long call do not stack: one long break shows")

        var flicker = Clock()
        flicker.use(for: 19 * 60 + 50)
        flicker.use(for: 10, busy: true)
        flicker.use(for: 20)
        flicker.use(for: 10, busy: true)
        flicker.use(for: 20)
        suite.expect(flicker.started.isEmpty, "the grace period restarts when the Mac turns busy again")
    }

    private static func choices(_ suite: TestSuite) {
        var skip = Clock()
        skip.use(for: 20 * 60)
        skip.events += skip.schedule.skip(at: skip.now)
        suite.expect(skip.events.last == .ended(.micro, completed: false) && skip.schedule.active == nil
                        && skip.schedule.remaining(until: .micro) == 20 * 60,
                     "skipping ends the break and starts the next stretch")

        var snooze = Clock()
        snooze.use(for: 20 * 60)
        snooze.events += snooze.schedule.snooze(at: snooze.now)
        snooze.use(for: 4 * 60 + 50)
        suite.expect(snooze.started.count == 1, "a snoozed break stays away for five minutes")
        snooze.use(for: 10)
        suite.expect(snooze.started.count == 2, "and comes back after them")

        var pause = Clock()
        pause.use(for: 10 * 60)
        pause.events += pause.schedule.pause(until: pause.now.addingTimeInterval(Support.shortPauseLength))
        pause.use(for: 59 * 60)
        suite.expect(pause.started.isEmpty && pause.schedule.isPaused, "nothing shows while paused")
        pause.use(for: 60)
        suite.expect(!pause.schedule.isPaused && pause.schedule.remaining(until: .micro) > 19 * 60,
                     "the pause runs out by itself and starts a fresh stretch")

        var resume = Clock()
        resume.events += resume.schedule.pause(until: resume.now.addingTimeInterval(3600))
        resume.schedule.resume(at: resume.now)
        resume.use(for: 20 * 60)
        suite.expect(resume.started.count == 1, "resuming early brings the schedule back")

        let evening = Date(timeIntervalSinceReferenceDate: 23 * 3600 + 5 * 60)
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC")!
        suite.expect(Support.startOfTomorrow(after: evening, calendar: utc)
                        == Date(timeIntervalSinceReferenceDate: 24 * 3600),
                     "pause until tomorrow ends at midnight")
    }

    private static func away(_ suite: TestSuite) {
        var lock = Clock()
        lock.use(for: 15 * 60)
        lock.events += lock.schedule.awayBegan(at: lock.now)
        lock.now = lock.now.addingTimeInterval(10 * 60)
        lock.events += lock.schedule.awayEnded(at: lock.now)
        lock.use(for: 10)
        suite.expect(lock.schedule.remaining(until: .long) > 59 * 60 && lock.started.isEmpty,
                     "a lock or sleep longer than a long break restarts both")

        var brief = Clock()
        brief.use(for: 15 * 60)
        brief.events += brief.schedule.awayBegan(at: brief.now)
        brief.now = brief.now.addingTimeInterval(30)
        brief.events += brief.schedule.awayEnded(at: brief.now)
        suite.expect(brief.schedule.remaining(until: .micro) == 20 * 60,
                     "a lock as long as the short break counts as it: the screen was out of sight")

        var short = Clock()
        short.use(for: 15 * 60)
        short.events += short.schedule.awayBegan(at: short.now)
        short.now = short.now.addingTimeInterval(5)
        short.events += short.schedule.awayEnded(at: short.now)
        suite.expect(short.schedule.remaining(until: .micro) < 6 * 60,
                     "locking for a moment does not count as a break")

        var during = Clock()
        during.use(for: 20 * 60)
        during.events += during.schedule.awayBegan(at: during.now)
        suite.expect(during.schedule.active == nil && during.events.last == .ended(.micro, completed: true),
                     "a break on screen when the Mac locks is over")
    }

    private static func sanitizing(_ suite: TestSuite) {
        suite.expect(Support.Style.sanitized(nil) == .island && Support.Style.sanitized("dim") == .dim
                        && Support.Style.sanitized("modal") == .island,
                     "an unknown style falls back to the island")
        let sounds = ["Glass", "Ping", "Tink"]
        suite.expect(Support.soundName(stored: nil, available: sounds) == nil
                        && Support.soundName(stored: "", available: sounds) == nil,
                     "breaks are silent unless a sound is chosen")
        suite.expect(Support.soundName(stored: "Ping", available: sounds) == "Ping",
                     "a chosen alert sound plays")
        suite.expect(Support.soundName(stored: "Sosumi", available: sounds) == nil,
                     "a sound this Mac no longer has stays silent rather than playing another")
        suite.expect(Support.sanitized(7, in: Support.microIntervalMinutes, fallback: 20) == 20
                        && Support.sanitized(30, in: Support.microIntervalMinutes, fallback: 20) == 30,
                     "intervals outside the offered list fall back to the default")
    }
}
