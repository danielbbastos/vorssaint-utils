// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AudioToolbox
import Foundation

/// Plays the macOS alert sound chosen for a break, once, at the alert volume
/// set in Sound settings, the same way Text Snippets plays its sound.
enum BreakSound {
    /// The alert sounds this Mac has, as the snippet picker lists them.
    static var available: [String] { TextSnippetSupport.alertSoundNames }

    static func play(for kind: BreakReminderSupport.Kind, defaults: UserDefaults = .standard) {
        let key = kind == .long ? DefaultsKey.breakReminderLongSound : DefaultsKey.breakReminderMicroSound
        guard let name = BreakReminderSupport.soundName(stored: defaults.string(forKey: key), available: available)
        else { return }
        play(named: name)
    }

    static func play(named name: String) {
        var soundID: SystemSoundID = 0
        let url = TextSnippetSupport.soundFileURL(for: name) as CFURL
        guard AudioServicesCreateSystemSoundID(url, &soundID) == noErr else { return }
        // The sound is released once it has finished playing.
        AudioServicesPlayAlertSoundWithCompletion(soundID) { AudioServicesDisposeSystemSoundID(soundID) }
    }
}
