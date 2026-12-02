// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import SwiftUI

/// Break reminder in the menu panel: the switch that starts and stops it,
/// when the next break falls due or until when breaks are paused, and the
/// same choices the break itself offers.
struct BreakReminderSection: View {
    var collapsible = true
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var breaks = BreakReminderService.shared
    @AppStorage(DefaultsKey.breakReminderEnabled) private var enabled = false

    var body: some View {
        let strings = FeatureStrings.breakReminder(l10n.language)
        // The switch sits beside the title because it turns the whole
        // feature on and off; beside the countdown it read as cancelling
        // only the next break.
        PanelSection(.breakReminder, title: strings.pageTitle, collapsible: collapsible,
                     headerAccessory: AnyView(featureSwitch(strings))) {
            VStack(alignment: .leading, spacing: 8) {
                // The minutes left change while the panel stays open.
                TimelineView(.periodic(from: Date(), by: 30)) { _ in
                    Text(status(strings))
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                        .lineLimit(2)
                }
                if breaks.running {
                    if breaks.pausedUntil != nil {
                        chip(strings.resume) { breaks.resume() }
                    } else {
                        HStack(spacing: 4) {
                            if breaks.activeBreak != nil {
                                chip(strings.snooze) { breaks.snooze() }
                            }
                            chip(strings.skip) { breaks.skip() }
                        }
                        HStack(spacing: 4) {
                            chip(strings.pauseHour) { breaks.pauseForAnHour() }
                            chip(strings.pauseTomorrow) { breaks.pauseUntilTomorrow() }
                        }
                    }
                }
            }
        }
    }

    private func featureSwitch(_ strings: BreakReminderStrings) -> some View {
        Toggle(strings.enable, isOn: $enabled)
            .toggleStyle(.switch)
            .controlSize(.mini)
            .labelsHidden()
            .help(strings.enable)
            .onChange(of: enabled) { _, _ in
                BreakReminderService.shared.syncWithPreferences()
                // The island carries breaks only while they are on.
                if AppFeature.notch.isAvailable { NotchService.shared.syncWithPreferences() }
            }
    }

    private func chip(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .buttonStyle(KeepAwakeChipStyle())
    }

    private func status(_ strings: BreakReminderStrings) -> String {
        guard breaks.running else { return strings.enable }
        if let paused = breaks.pausedUntil {
            return String(format: strings.pausedUntilFormat,
                          paused.formatted(.dateTime.hour().minute().locale(l10n.language.formattingLocale())))
        }
        if let active = breaks.activeBreak {
            return active.kind == .long ? strings.restAway : strings.lookAway
        }
        guard let next = breaks.nextBreak else { return strings.pageTitle }
        let minutes = max(1, Int((next.timeIntervalSinceNow / 60).rounded(.up)))
        return String(format: strings.nextBreakFormat, strings.minutes(minutes))
    }
}
