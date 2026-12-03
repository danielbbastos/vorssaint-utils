// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

// Synthesizes the wind chime that Break reminder can play as a break starts:
// a small glass furin struck by its clapper three times as the wind swings
// it, each strike softer than the last. Made from sine partials rather than
// a recording, so the sound is the project's own and can be rebuilt here.
//
//   swift Tools/MakeWindChime.swift <output.wav>
//   afconvert -f caff -d ima4 <output.wav> Resources/Sounds/WindChime.caf

import Foundation

let arguments = CommandLine.arguments
guard arguments.count == 2 else {
    FileHandle.standardError.write(Data("usage: MakeWindChime <output.wav>\n".utf8))
    exit(2)
}

let sampleRate = 44_100.0
let duration = 4.2
let count = Int(sampleRate * duration)

/// A glass bell's partials sit above the fundamental at inharmonic ratios,
/// each dying away faster than the one below it. Each partial is a pair of
/// slightly detuned sines, whose slow beating is the shimmer of thin glass.
struct Partial {
    let ratio: Double
    let level: Double
    let decay: Double
    let beat: Double
}

let fundamental = 1_975.0  // B6, about where a small furin rings
let partials = [
    Partial(ratio: 1.00, level: 1.00, decay: 1.60, beat: 2.3),
    Partial(ratio: 2.32, level: 0.36, decay: 0.85, beat: 3.1),
    Partial(ratio: 4.25, level: 0.14, decay: 0.40, beat: 4.4),
    Partial(ratio: 6.63, level: 0.05, decay: 0.20, beat: 5.7),
]

/// The clapper meets the glass three times; later strikes are softer and
/// wake the upper partials less, as a weaker tap does.
struct Strike {
    let time: Double
    let force: Double
    let brightness: Double
}

let strikes = [
    Strike(time: 0.00, force: 1.00, brightness: 1.00),
    Strike(time: 0.62, force: 0.55, brightness: 0.70),
    Strike(time: 1.48, force: 0.32, brightness: 0.50),
]

var samples = [Double](repeating: 0, count: count)
for strike in strikes {
    let start = Int(strike.time * sampleRate)
    for index in start..<count {
        let t = Double(index - start) / sampleRate
        // A 6 ms rise keeps the strike soft and free of clicks.
        let attack = min(1, t / 0.006)
        var value = 0.0
        for (number, partial) in partials.enumerated() {
            let level = partial.level * pow(strike.brightness, Double(number))
            let envelope = exp(-t / partial.decay)
            guard envelope > 0.0005 else { continue }
            let frequency = fundamental * partial.ratio
            let a = sin(2 * .pi * frequency * t)
            let b = sin(2 * .pi * (frequency + partial.beat) * t)
            value += level * envelope * (a + b) / 2
        }
        samples[index] += strike.force * attack * value
    }
}

// As loud as the macOS alert sounds it sits beside in the picker: the
// loudest 400 ms is set to -23 dBFS RMS, the middle of /System/Library/Sounds
// and the level of Crystal (Glass), the closest of them to a chime. A fade
// lets the file end in silence.
let targetRMS = pow(10, -23.0 / 20)
let window = Int(0.4 * sampleRate)
var sumOfSquares = 0.0, loudest = 0.0
for index in samples.indices {
    sumOfSquares += samples[index] * samples[index]
    if index >= window { sumOfSquares -= samples[index - window] * samples[index - window] }
    loudest = max(loudest, sumOfSquares / Double(min(index + 1, window)))
}
let gain = targetRMS / sqrt(loudest)
let fadeStart = Int((duration - 0.4) * sampleRate)
for index in samples.indices {
    var value = samples[index] * gain
    if index >= fadeStart { value *= Double(count - index) / Double(count - fadeStart) }
    samples[index] = value
}

// 16-bit mono PCM WAV.
var data = Data()
func append<T: FixedWidthInteger>(_ value: T) { withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) } }
data.append(contentsOf: Array("RIFF".utf8)); append(UInt32(36 + count * 2))
data.append(contentsOf: Array("WAVE".utf8)); data.append(contentsOf: Array("fmt ".utf8))
append(UInt32(16)); append(UInt16(1)); append(UInt16(1))
append(UInt32(sampleRate)); append(UInt32(sampleRate) * 2); append(UInt16(2)); append(UInt16(16))
data.append(contentsOf: Array("data".utf8)); append(UInt32(count * 2))
for value in samples { append(Int16(max(-1, min(1, value)) * Double(Int16.max))) }
try data.write(to: URL(fileURLWithPath: arguments[1]))
