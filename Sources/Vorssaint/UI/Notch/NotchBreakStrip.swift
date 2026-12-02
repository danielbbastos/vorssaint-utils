// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import SwiftUI

/// The closed island during a break: the eyes left of the camera and the
/// time left on the right, in a calm teal. A click offers Skip, a snooze and
/// the pauses; nothing else about the island changes.
struct NotchBreakStrip: View {
    @ObservedObject var service: NotchService
    var displayGeometry: NotchGeometry? = nil
    @ObservedObject private var breaks = BreakReminderService.shared
    @ObservedObject private var l10n = L10n.shared

    var body: some View {
        // A break ending clears it before the strip has left.
        NotchStripHold(breaks.activeBreak, shows: breaks.activeBreak != nil) { active in
            if let active {
                TimelineView(.periodic(from: active.start, by: 1)) { context in
                    strip(active, now: context.date)
                }
            }
        }
    }

    private func strip(_ active: BreakReminderSupport.ActiveBreak, now: Date) -> some View {
        let geometry = displayGeometry ?? service.compactActivityGeometry
        let height = geometry.compactActivityContentHeight
        let wing = geometry.compactActivityWingWidth
        let iconSize = NotchTimerSupport.stripIconSize(height: height)
        let textSize = NotchTimerSupport.stripTextSize(height: height)
        let strings = FeatureStrings.breakReminder(l10n.language)
        let text = NotchBreakSupport.countdownText(active.remaining(at: now))
        return Button { NotchBreakSupport.showMenu() } label: {
            HStack(spacing: 0) {
                Group {
                    if wing >= 28 {
                        Image(systemName: NotchBreakSupport.symbol)
                            .font(.system(size: iconSize, weight: .medium))
                    }
                }
                .padding(.leading, geometry.compactActivityEdgeInset(boxHeight: iconSize, radius: iconSize / 2))
                .frame(width: wing, height: height, alignment: .leading)
                Color.clear.frame(width: geometry.compactActivityCameraGap)
                Group {
                    if wing >= 42 {
                        Text(text)
                            .font(.system(size: textSize, weight: .medium)).monospacedDigit()
                            .lineLimit(1).minimumScaleFactor(0.65)
                            // 10:00 becoming 9:59 narrows the reading; the
                            // service measures the same text for the wings.
                            .onChange(of: NotchAgentSupport.readingShape(text)) { _, _ in
                                DispatchQueue.main.async { service.refreshPresentation() }
                            }
                    }
                }
                .padding(.trailing, geometry.compactActivityEdgeInset(boxHeight: textSize * 0.72, radius: 0))
                .frame(width: wing, height: height, alignment: .trailing)
            }
            .foregroundStyle(.teal)
            .frame(height: height)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, geometry.compactActivityHorizontalPadding)
        .padding(.top, geometry.compactActivityTopPadding)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(active.kind == .long ? strings.restAway : strings.lookAway)
        .accessibilityValue(text)
        .accessibilityIdentifier("notch.breakReminder")
    }
}
