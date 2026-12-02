// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit

/// A break on screen as a live activity of the closed island. Between breaks
/// the island is left alone; only the break itself, a few seconds or minutes,
/// takes the strip.
enum NotchBreakSupport {
    static let symbol = BreakReminderSupport.symbol

    /// Whether breaks go to the island: the style asks for it and the island runs.
    static func showsActivity(in defaults: UserDefaults = .standard) -> Bool {
        NotchSupport.isEnabled(in: defaults) && AppFeature.breakReminder.isAvailable(in: defaults)
            && defaults.bool(forKey: DefaultsKey.breakReminderEnabled)
            && BreakReminderSupport.Style.sanitized(defaults.string(forKey: DefaultsKey.breakReminderStyle)) == .island
    }

    /// Whether the island is on screen to take the break now. Hidden for a
    /// full-screen app it would be missed, so the pill stands in.
    static func islandIsShowing() -> Bool {
        let island = NotchService.shared
        return showsActivity() && island.running && !island.hiddenInFullscreen
    }

    /// "0:20", "4:59": whole seconds left, rounded up so the last second still reads 0:01.
    static func countdownText(_ remaining: TimeInterval) -> String {
        let seconds = max(0, Int(remaining.rounded(.up)))
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }

    /// The wider side, the eyes or the time left, with the timer's clearance
    /// from the silhouette's curve and air beside the camera.
    static func stripWing(remaining: TimeInterval, in geometry: NotchGeometry) -> CGFloat {
        let provisional = geometry.compactTimerGeometry(showsDownloads: false,
                                                        wing: NotchTimerSupport.stripWingRange.lowerBound)
        let height = provisional.compactActivityContentHeight
        let textSize = NotchTimerSupport.stripTextSize(height: height)
        let reading = (NotchAgentSupport.readingShape(countdownText(remaining)) as NSString)
            .size(withAttributes: [.font: NSFont.monospacedDigitSystemFont(ofSize: textSize, weight: .medium)])
            .width.rounded(.up)
        let iconSize = NotchTimerSupport.stripIconSize(height: height)
        let mark = NotchKeepAwakeSupport.symbolWidth(symbol, size: iconSize)
            + provisional.compactActivityEdgeInset(boxHeight: iconSize, radius: iconSize / 2)
        return max(reading + provisional.compactActivityEdgeInset(boxHeight: textSize * 0.72, radius: 0), mark)
            + NotchTimerSupport.stripCameraGap
    }

    /// The choices a click on the strip offers. A menu rather than a page of
    /// its own, so the island gains no new section for a few seconds of use.
    static func showMenu() {
        let strings = FeatureStrings.breakReminder(L10n.shared.language)
        let menu = NSMenu()
        let service = BreakReminderService.shared
        for (title, action) in [(strings.skip, service.skip), (strings.snooze, service.snooze),
                                (strings.pauseHour, service.pauseForAnHour),
                                (strings.pauseTomorrow, service.pauseUntilTomorrow)] {
            menu.addItem(ClosureMenuItem(title: title, action: action))
        }
        menu.popUp(positioning: nil, at: NSEvent.mouseLocation, in: nil)
    }
}

/// A menu item that runs a closure, for menus built on the spot.
final class ClosureMenuItem: NSMenuItem {
    private let handler: () -> Void

    init(title: String, action handler: @escaping () -> Void) {
        self.handler = handler
        super.init(title: title, action: #selector(run), keyEquivalent: "")
        target = self
    }

    @available(*, unavailable)
    required init(coder: NSCoder) { fatalError("init(coder:) is not used") }

    @objc private func run() { handler() }
}
