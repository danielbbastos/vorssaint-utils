// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit
import Combine
import CoreGraphics
import os

/// Reminds the person at the Mac to rest their eyes, as quietly as it can:
/// a countdown in the Dynamic Island, or a small pill where the island is off.
/// Nothing takes focus, nothing makes a sound, and typing carries on.
///
/// The decisions live in `BreakReminderSupport.Schedule`; this class feeds it
/// readings (time, idle, whether the Mac is busy) and shows what it decides.
/// Nothing runs while the feature is off: no timer, no observers.
final class BreakReminderService: ObservableObject {
    static let shared = BreakReminderService()
    /// Readings, holds and where each break went, for `log stream` when a
    /// break does not show. Debug level, so nothing is kept unless asked for.
    private static let log = Logger(subsystem: Bundle.main.bundleIdentifier ?? "vorssaint",
                                    category: "break-reminder")

    /// The break on screen, for the island, the pill and the menu panel.
    @Published private(set) var activeBreak: BreakReminderSupport.ActiveBreak?
    /// When a pause the user chose ends.
    @Published private(set) var pausedUntil: Date?
    /// When the next break falls due with steady use, for the panel.
    @Published private(set) var nextBreak: Date?
    @Published private(set) var running = false

    private var schedule = BreakReminderSupport.Schedule(settings: .init())
    private var timer: Timer?
    private var observers: [(NotificationCenter, NSObjectProtocol)] = []
    private let presenter = BreakPromptPresenter()

    /// Idle is read about this often while the schedule runs, so time away is
    /// noticed within a few seconds of it covering a break. A reading is one
    /// cheap call into the event system.
    private static let readingInterval: TimeInterval = 10
    /// Whether a call or full screen holds a break is asked only this close
    /// to one falling due, or while one waits.
    private static let busyLookahead: TimeInterval = 15

    private init() {}

    static var isEnabled: Bool {
        AppFeature.breakReminder.isAvailable && UserDefaults.standard.bool(forKey: DefaultsKey.breakReminderEnabled)
    }

    func syncWithPreferences() {
        if Self.isEnabled { start() } else { stop() }
    }

    // MARK: Lifecycle

    private func start() {
        let settings = Self.settings()
        if running {
            // Intervals or the style changed in Settings.
            schedule.settings = settings
            presenter.update(style: Self.style, activeBreak: activeBreak)
            read()
            return
        }
        let saved = UserDefaults.standard.double(forKey: DefaultsKey.breakReminderPausedUntil)
        let pause = saved > 0 ? Date(timeIntervalSince1970: saved) : nil
        schedule = BreakReminderSupport.Schedule(settings: settings,
                                                 pausedUntil: pause.flatMap { $0 > Date() ? $0 : nil })
        running = true
        Self.log.info("started: every \(settings.microInterval, privacy: .public)s for \(settings.microLength, privacy: .public)s, style \(Self.style.rawValue, privacy: .public)")
        installObservers()
        read()
    }

    func stop() {
        guard running else { return }
        Self.log.info("stopped")
        running = false
        timer?.invalidate()
        timer = nil
        for (center, observer) in observers { center.removeObserver(observer) }
        observers = []
        presenter.dismiss()
        activeBreak = nil
        nextBreak = nil
        pausedUntil = nil
    }

    private func installObservers() {
        let workspace = NSWorkspace.shared.notificationCenter
        let distributed = DistributedNotificationCenter.default()
        func observe(_ center: NotificationCenter, _ name: Notification.Name, _ action: @escaping () -> Void) {
            observers.append((center, center.addObserver(forName: name, object: nil, queue: .main) { _ in action() }))
        }
        #if VORSSAINT_DEVELOPMENT
        // Starts a break on request, so a build can be checked without
        // waiting out an interval.
        observe(distributed, Notification.Name("com.vorssaint.utils.dev.break-preview")) { [weak self] in
            self?.preview()
        }
        #endif
        // Sleep, a locked screen and another user's session all take the
        // screen out of sight; what counts is how long.
        observe(workspace, NSWorkspace.willSleepNotification) { [weak self] in self?.awayBegan() }
        observe(workspace, NSWorkspace.didWakeNotification) { [weak self] in self?.awayEnded() }
        observe(workspace, NSWorkspace.sessionDidResignActiveNotification) { [weak self] in self?.awayBegan() }
        observe(workspace, NSWorkspace.sessionDidBecomeActiveNotification) { [weak self] in self?.awayEnded() }
        observe(distributed, Notification.Name("com.apple.screenIsLocked")) { [weak self] in self?.awayBegan() }
        observe(distributed, Notification.Name("com.apple.screenIsUnlocked")) { [weak self] in self?.awayEnded() }
        // The pill follows the display arrangement.
        observe(.default, NSApplication.didChangeScreenParametersNotification) { [weak self] in
            guard let self else { return }
            self.presenter.update(style: Self.style, activeBreak: self.activeBreak)
        }
    }

    // MARK: Readings

    private func read() {
        guard running else { return }
        let now = Date()
        let busy = busyNow(at: now)
        let idle = Self.idleSeconds
        handle(schedule.read(at: now, idle: idle, busy: busy))
        Self.log.debug("""
            reading: idle \(idle, format: .fixed(precision: 0), privacy: .public)s busy \(busy, privacy: .public) \
            micro left \(self.schedule.remaining(until: .micro), format: .fixed(precision: 0), privacy: .public)s \
            due \(String(describing: self.schedule.due), privacy: .public) \
            active \(self.schedule.active != nil, privacy: .public)
            """)
        scheduleNextReading(after: now)
    }

    /// Only asked when a break is close or waiting, which keeps the window
    /// list and device reads out of the steady state.
    private func busyNow(at now: Date) -> Bool {
        let close = schedule.due != nil
            || min(schedule.remaining(until: .micro), schedule.remaining(until: .long)) <= Self.busyLookahead
        guard close, schedule.active == nil else { return false }
        let defaults = UserDefaults.standard
        let microphone = defaults.bool(forKey: DefaultsKey.breakReminderPauseForMicrophone)
            && BreakBusySignals.microphoneInUse()
        let camera = defaults.bool(forKey: DefaultsKey.breakReminderPauseForCamera) && BreakBusySignals.cameraInUse()
        let fullscreen = defaults.bool(forKey: DefaultsKey.breakReminderPauseInFullscreen)
            && BreakBusySignals.fullscreenMediaInFront()
        if microphone || camera || fullscreen {
            Self.log.info("holding: microphone \(microphone, privacy: .public) camera \(camera, privacy: .public) full screen \(fullscreen, privacy: .public)")
        }
        return microphone || camera || fullscreen
    }

    private func scheduleNextReading(after now: Date) {
        timer?.invalidate()
        var delay = Self.readingInterval
        if let deadline = schedule.nextDeadline(after: now) {
            delay = min(delay, max(0.5, deadline.timeIntervalSince(now)))
        }
        // A pause holds everything, so nothing needs reading until it ends.
        if let paused = schedule.pausedUntil { delay = max(1, paused.timeIntervalSince(now)) }
        let timer = Timer(timeInterval: delay, repeats: false) { [weak self] _ in self?.read() }
        timer.tolerance = min(2, delay * 0.2)
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
        publishState(now: now)
    }

    private func publishState(now: Date) {
        if pausedUntil != schedule.pausedUntil { pausedUntil = schedule.pausedUntil }
        let next: Date? = schedule.isPaused || schedule.active != nil ? nil
            : now.addingTimeInterval(min(schedule.remaining(until: .micro), schedule.remaining(until: .long)))
        // With steady use the due time stays put, so only a real shift (time
        // away, a break, a choice) is published and redraws the panel.
        let moved: Bool
        switch (nextBreak, next) {
        case let (old?, new?): moved = abs(old.timeIntervalSince(new)) >= 15
        case (nil, nil): moved = false
        default: moved = true
        }
        if moved { nextBreak = next }
        let saved = schedule.pausedUntil?.timeIntervalSince1970 ?? 0
        if UserDefaults.standard.double(forKey: DefaultsKey.breakReminderPausedUntil) != saved {
            UserDefaults.standard.set(saved, forKey: DefaultsKey.breakReminderPausedUntil)
        }
    }

    private func handle(_ events: [BreakReminderSupport.Event]) {
        for event in events {
            switch event {
            case .started(let active):
                Self.log.info("break started: \(active.kind.rawValue, privacy: .public), island \(NotchBreakSupport.islandIsShowing(), privacy: .public)")
                activeBreak = active
                BreakSound.play(for: active.kind)
                logIslandState()
            case .ended:
                activeBreak = nil
            }
        }
        if !events.isEmpty { presenter.update(style: Self.style, activeBreak: activeBreak) }
    }

    /// What the island made of a break a moment after it started, for
    /// `log stream` when a break does not show.
    private func logIslandState() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            let island = NotchService.shared
            let window = island.presentationWindow
            Self.log.info("""
                island: running \(island.running, privacy: .public) hidden \(island.hiddenInFullscreen, privacy: .public) \
                activities \(island.compactActivities.map(\.rawValue).joined(separator: ","), privacy: .public) \
                shows \(island.compactActivity?.rawValue ?? "none", privacy: .public) \
                window visible \(window?.isVisible ?? false, privacy: .public) \
                frame \(NSStringFromRect(window?.frame ?? .zero), privacy: .public)
                """)
        }
    }

    func preview() { act { $0.preview(at: Date()) } }

    // MARK: User choices

    func skip() { act { $0.skip(at: Date()) } }
    func snooze() { act { $0.snooze(at: Date()) } }
    func pauseForAnHour() { act { $0.pause(until: Date().addingTimeInterval(BreakReminderSupport.shortPauseLength)) } }
    func pauseUntilTomorrow() { act { $0.pause(until: BreakReminderSupport.startOfTomorrow(after: Date())) } }

    func resume() {
        guard running else { return }
        schedule.resume(at: Date())
        read()
    }

    private func act(_ change: (inout BreakReminderSupport.Schedule) -> [BreakReminderSupport.Event]) {
        guard running else { return }
        handle(change(&schedule))
        // A choice with nothing on screen still changes what shows next.
        presenter.update(style: Self.style, activeBreak: activeBreak)
        read()
    }

    private func awayBegan() {
        guard running else { return }
        handle(schedule.awayBegan(at: Date()))
        timer?.invalidate()
        timer = nil
    }

    private func awayEnded() {
        guard running else { return }
        handle(schedule.awayEnded(at: Date()))
        read()
    }

    // MARK: Preferences

    static var style: BreakReminderSupport.Style {
        BreakReminderSupport.Style.sanitized(UserDefaults.standard.string(forKey: DefaultsKey.breakReminderStyle))
    }

    private static func settings() -> BreakReminderSupport.Settings {
        let defaults = UserDefaults.standard
        return BreakReminderSupport.settings(
            microInterval: defaults.integer(forKey: DefaultsKey.breakReminderMicroInterval),
            microLength: defaults.integer(forKey: DefaultsKey.breakReminderMicroLength),
            longEnabled: defaults.bool(forKey: DefaultsKey.breakReminderLongEnabled),
            longInterval: defaults.integer(forKey: DefaultsKey.breakReminderLongInterval),
            longLength: defaults.integer(forKey: DefaultsKey.breakReminderLongLength))
    }

    /// Seconds since the last keyboard, pointer or trackpad input in this
    /// session. Reading it needs no permission.
    private static var idleSeconds: TimeInterval {
        guard let any = CGEventType(rawValue: ~0) else { return 0 }
        return CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: any)
    }
}
