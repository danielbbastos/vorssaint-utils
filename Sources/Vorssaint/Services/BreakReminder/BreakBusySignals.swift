// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit
import CoreAudio
import CoreMediaIO
import IOKit.pwr_mgt

/// Whether the Mac is in the middle of something a break should not
/// interrupt: a call (microphone or camera running) or a full-screen video
/// or presentation in front. Read on demand, only around the time a break falls due, so nothing
/// listens while the schedule is far from a break.
///
/// None of these readings asks for a permission: a device's running state is
/// public to every process, and full screen is judged from window bounds and
/// Space types, never window titles or contents.
enum BreakBusySignals {
    static func isBusy(microphone: Bool, camera: Bool, fullscreen: Bool) -> Bool {
        (microphone && microphoneInUse()) || (camera && cameraInUse()) || (fullscreen && fullscreenMediaInFront())
    }

    // MARK: Microphone

    /// Any input device running for any process. Output-only devices are
    /// left out, so music playing does not count as a call.
    static func microphoneInUse() -> Bool {
        audioDevices().contains { hasInput($0) && isRunningSomewhere($0) }
    }

    private static func audioDevices() -> [AudioObjectID] {
        var address = AudioObjectPropertyAddress(mSelector: kAudioHardwarePropertyDevices,
                                                 mScope: kAudioObjectPropertyScopeGlobal,
                                                 mElement: kAudioObjectPropertyElementMain)
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &size) == noErr,
              size > 0 else { return [] }
        var devices = [AudioObjectID](repeating: 0, count: Int(size) / MemoryLayout<AudioObjectID>.size)
        guard AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &size, &devices)
                == noErr else { return [] }
        return devices
    }

    private static func hasInput(_ device: AudioObjectID) -> Bool {
        var address = AudioObjectPropertyAddress(mSelector: kAudioDevicePropertyStreams,
                                                 mScope: kAudioDevicePropertyScopeInput,
                                                 mElement: kAudioObjectPropertyElementMain)
        var size: UInt32 = 0
        return AudioObjectGetPropertyDataSize(device, &address, 0, nil, &size) == noErr && size > 0
    }

    private static func isRunningSomewhere(_ device: AudioObjectID) -> Bool {
        var address = AudioObjectPropertyAddress(mSelector: kAudioDevicePropertyDeviceIsRunningSomewhere,
                                                 mScope: kAudioObjectPropertyScopeGlobal,
                                                 mElement: kAudioObjectPropertyElementMain)
        var running: UInt32 = 0
        var size = UInt32(MemoryLayout<UInt32>.size)
        return AudioObjectGetPropertyData(device, &address, 0, nil, &size, &running) == noErr && running != 0
    }

    // MARK: Camera

    /// Any video capture device running for any process.
    static func cameraInUse() -> Bool {
        var address = CMIOObjectPropertyAddress(mSelector: CMIOObjectPropertySelector(kCMIOHardwarePropertyDevices),
                                                mScope: CMIOObjectPropertyScope(kCMIOObjectPropertyScopeGlobal),
                                                mElement: CMIOObjectPropertyElement(kCMIOObjectPropertyElementMain))
        var size: UInt32 = 0
        let system = CMIOObjectID(kCMIOObjectSystemObject)
        guard CMIOObjectGetPropertyDataSize(system, &address, 0, nil, &size) == noErr, size > 0 else { return false }
        var devices = [CMIOObjectID](repeating: 0, count: Int(size) / MemoryLayout<CMIOObjectID>.size)
        var used: UInt32 = 0
        guard CMIOObjectGetPropertyData(system, &address, 0, nil, size, &used, &devices) == noErr else { return false }
        return devices.contains { device in
            var running = CMIOObjectPropertyAddress(
                mSelector: CMIOObjectPropertySelector(kCMIODevicePropertyDeviceIsRunningSomewhere),
                mScope: CMIOObjectPropertyScope(kCMIOObjectPropertyScopeWildcard),
                mElement: CMIOObjectPropertyElement(kCMIOObjectPropertyElementWildcard))
            var value: UInt32 = 0
            var read: UInt32 = 0
            return CMIOObjectGetPropertyData(device, &running, 0, nil, UInt32(MemoryLayout<UInt32>.size), &read, &value)
                == noErr && value != 0
        }
    }

    // MARK: Full screen

    /// A full-screen app in front while another app keeps the display awake:
    /// a film, a presentation or a call. Working in full screen on its own
    /// does not hold breaks, or someone who works that way would never get one.
    static func fullscreenMediaInFront() -> Bool {
        displayKeptAwake() && fullscreenInFront()
    }

    /// Reads the power assertions every process holds, as `pmset -g
    /// assertions` does. Public, and asks for no permission.
    static func displayKeptAwake() -> Bool {
        var raw: Unmanaged<CFDictionary>?
        guard IOPMCopyAssertionsByProcess(&raw) == kIOReturnSuccess,
              let byProcess = raw?.takeRetainedValue() as? [NSNumber: [[String: Any]]] else { return false }
        let assertions = byProcess.flatMap { pid, list in
            list.compactMap { entry in
                (entry[kIOPMAssertionTypeKey as String] as? String).map { (pid: pid.int32Value, type: $0) }
            }
        }
        return BreakReminderSupport.anotherAppKeepsDisplayAwake(
            assertions, ownPID: ProcessInfo.processInfo.processIdentifier)
    }

    /// A full-screen Space, or an app's own full screen (games, video
    /// players), on the display that has the keyboard focus. The island
    /// already answers both questions for hiding itself; the same readings
    /// serve here.
    static func fullscreenInFront() -> Bool {
        guard let screen = NSScreen.main else { return false }
        let display = screen.notchDisplayID
        if SpaceWindowBridge.topology()?.isFullscreen(on: display, separateSpaces: NSScreen.screensHaveSeparateSpaces)
            == true { return true }
        return NotchAppFullscreen.coveredDisplays().contains(display)
    }
}
