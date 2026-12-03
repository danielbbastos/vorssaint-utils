// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit
import SwiftUI

/// Shows a break where the chosen style puts it. The island draws its own
/// strip from the service; this owns the pill and the dimming, both of which
/// stay out of the way: neither window ever becomes key or main, the dimming
/// lets every click through, and nothing is announced with a sound.
final class BreakPromptPresenter {
    /// How dark the soft dim gets. An overlay, not the display brightness,
    /// so it goes away with the app if anything goes wrong.
    static let dimOpacity: CGFloat = 0.6

    private var pill: NSPanel?
    private var dims: [NSPanel] = []

    func update(style: BreakReminderSupport.Style, activeBreak: BreakReminderSupport.ActiveBreak?) {
        guard let activeBreak else { dismiss(); return }
        let usesIsland = style == .island && NotchBreakSupport.islandIsShowing()
        if usesIsland {
            dismiss()
            return
        }
        showPill(for: activeBreak)
        if style == .dim { showDims() } else { removeDims() }
    }

    func dismiss() {
        pill?.orderOut(nil)
        pill = nil
        removeDims()
    }

    // MARK: Pill

    private func showPill(for activeBreak: BreakReminderSupport.ActiveBreak) {
        let screen = Self.screenInUse()
        let view = BreakPromptPill(activeBreak: activeBreak)
        let panel = pill ?? Self.makePanel()
        let host = FirstClickHostingView(rootView: view)
        panel.contentView = host
        let size = host.fittingSize
        let frame = screen.visibleFrame
        panel.setFrame(NSRect(x: frame.midX - size.width / 2, y: frame.maxY - size.height - 10,
                              width: size.width, height: size.height), display: true)
        if pill == nil {
            panel.alphaValue = 0
            panel.orderFrontRegardless()
            Self.fade(panel, to: 1)
        }
        pill = panel
    }

    // MARK: Dimming

    private func showDims() {
        let screens = NSScreen.screens
        guard dims.count != screens.count || zip(dims, screens).contains(where: { $0.frame != $1.frame }) else { return }
        removeDims()
        for screen in screens {
            let panel = Self.makePanel()
            panel.ignoresMouseEvents = true
            // Dark enough to make looking away the easier thing to do; the
            // overlay still lets every click and keystroke through.
            panel.backgroundColor = NSColor.black.withAlphaComponent(BreakPromptPresenter.dimOpacity)
            panel.level = NSWindow.Level(rawValue: NSWindow.Level.statusBar.rawValue - 1)
            panel.setFrame(screen.frame, display: false)
            panel.alphaValue = 0
            panel.orderFrontRegardless()
            Self.fade(panel, to: 1)
            dims.append(panel)
        }
    }

    private func removeDims() {
        dims.forEach { $0.orderOut(nil) }
        dims = []
    }

    // MARK: Helpers

    private static func makePanel() -> NSPanel {
        let panel = QuietPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel],
                               backing: .buffered, defer: true)
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.level = .statusBar
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        return panel
    }

    /// The display with the pointer is the one being looked at.
    private static func screenInUse() -> NSScreen {
        let mouse = NSEvent.mouseLocation
        return NSScreen.screens.first { $0.frame.contains(mouse) } ?? NSScreen.main ?? NSScreen.screens[0]
    }

    private static func fade(_ window: NSWindow, to alpha: CGFloat) {
        guard !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion else { window.alphaValue = alpha; return }
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.6
            window.animator().alphaValue = alpha
        }
    }
}

/// Never takes the keyboard: typing keeps going to the app in front.
private final class QuietPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

/// A non-activating panel would otherwise spend the first click on focus.
private final class FirstClickHostingView<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

/// The pill: what to do, the time left, and the two ways out.
struct BreakPromptPill: View {
    let activeBreak: BreakReminderSupport.ActiveBreak
    @ObservedObject private var l10n = L10n.shared

    var body: some View {
        let strings = FeatureStrings.breakReminder(l10n.language)
        TimelineView(.periodic(from: activeBreak.start, by: 1)) { context in
            HStack(spacing: 10) {
                Image(systemName: NotchBreakSupport.symbol)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.teal)
                Text(activeBreak.kind == .long ? strings.restAway : strings.lookAway)
                    .font(.system(size: 14, weight: .medium))
                Text(NotchBreakSupport.countdownText(activeBreak.remaining(at: context.date)))
                    .font(.system(size: 14, weight: .medium)).monospacedDigit()
                    .foregroundStyle(.secondary)
                Button(strings.snooze) { BreakReminderService.shared.snooze() }
                    .buttonStyle(KeepAwakeChipStyle())
                    .fixedSize()
                Button(strings.skip) { BreakReminderService.shared.skip() }
                    .buttonStyle(KeepAwakeChipStyle())
                    .fixedSize()
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background(Capsule().fill(.regularMaterial))
            .overlay(Capsule().strokeBorder(Color.primary.opacity(0.08)))
            .padding(6)
        }
        .fixedSize()
        .accessibilityElement(children: .contain)
        .accessibilityLabel(strings.pageTitle)
    }
}
