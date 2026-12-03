// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AudioToolbox
import Foundation

/// Plays the sound chosen for a break, once, at the alert volume set in
/// Sound settings, the same way Text Snippets plays its sound. Besides the
/// macOS alert sounds there is a wind chime of the app's own, made by
/// `Tools/MakeWindChime.swift`.
enum BreakSound {
    /// The stored name of the bundled wind chime. macOS has no sound by
    /// that name, so it cannot be mistaken for one.
    static let windChime = "WindChime"

    /// Every sound a break can play: the wind chime, then the macOS alert
    /// sounds as the snippet picker lists them.
    static var available: [String] { [windChime] + TextSnippetSupport.alertSoundNames }

    static func play(for kind: BreakReminderSupport.Kind, defaults: UserDefaults = .standard) {
        let key = kind == .long ? DefaultsKey.breakReminderLongSound : DefaultsKey.breakReminderMicroSound
        guard let name = BreakReminderSupport.soundName(stored: defaults.string(forKey: key), available: available)
        else { return }
        play(named: name)
    }

    static func play(named name: String) {
        let url: URL
        if name == windChime {
            guard let bundled = Bundle.main.url(forResource: windChime, withExtension: "caf", subdirectory: "Sounds")
            else { return }
            url = bundled
        } else {
            url = TextSnippetSupport.soundFileURL(for: name)
        }
        var soundID: SystemSoundID = 0
        guard AudioServicesCreateSystemSoundID(url as CFURL, &soundID) == noErr else { return }
        // The sound is released once it has finished playing.
        AudioServicesPlayAlertSoundWithCompletion(soundID) { AudioServicesDisposeSystemSoundID(soundID) }
    }
}
