import AVFAudio
import Foundation

@MainActor
final class GameAudioController {
    static let shared = GameAudioController()

    private var musicPlayer: AVAudioPlayer?
    private var movePlayer: AVAudioPlayer?
    private var collisionPlayer: AVAudioPlayer?
    private var completionPlayer: AVAudioPlayer?

    private init() {
        movePlayer = makeEffectPlayer(notes: [(frequency: 640, duration: 0.055)], volume: 0.14)
        collisionPlayer = makeEffectPlayer(notes: [(frequency: 190, duration: 0.10)], volume: 0.2)
        completionPlayer = makeEffectPlayer(
            notes: [
                (frequency: 660, duration: 0.11),
                (frequency: 880, duration: 0.18)
            ],
            volume: 0.24
        )
    }

    func setMusicEnabled(_ isEnabled: Bool) {
        if isEnabled {
            prepareMusicIfNeeded()
            musicPlayer?.play()
        } else {
            musicPlayer?.pause()
        }
    }

    func playMove(isEnabled: Bool) {
        guard isEnabled else { return }
        play(movePlayer)
    }

    func playCollision(isEnabled: Bool) {
        guard isEnabled else { return }
        play(collisionPlayer)
    }

    func playCompletion(isEnabled: Bool) {
        guard isEnabled else { return }
        play(completionPlayer)
    }

    private func prepareMusicIfNeeded() {
        guard musicPlayer == nil,
              let url = Bundle.main.url(
                forResource: "Mechanical_Runner",
                withExtension: "mp3"
              ),
              let player = try? AVAudioPlayer(contentsOf: url) else {
            return
        }

        player.numberOfLoops = -1
        player.volume = 0.28
        player.prepareToPlay()
        musicPlayer = player
    }

    private func play(_ player: AVAudioPlayer?) {
        player?.currentTime = 0
        player?.play()
    }

    private func makeEffectPlayer(
        notes: [(frequency: Double, duration: Double)],
        volume: Float
    ) -> AVAudioPlayer? {
        guard let player = try? AVAudioPlayer(data: waveData(notes: notes)) else {
            return nil
        }

        player.volume = volume
        player.prepareToPlay()
        return player
    }

    private func waveData(
        notes: [(frequency: Double, duration: Double)]
    ) -> Data {
        let sampleRate = 44_100
        var samples: [Int16] = []

        for note in notes {
            let sampleCount = max(1, Int(Double(sampleRate) * note.duration))
            for index in 0..<sampleCount {
                let time = Double(index) / Double(sampleRate)
                let fadeIn = min(1, Double(index) / (Double(sampleRate) * 0.008))
                let fadeOut = min(
                    1,
                    Double(sampleCount - index) / (Double(sampleRate) * 0.025)
                )
                let envelope = min(fadeIn, fadeOut)
                let value = sin(2 * .pi * note.frequency * time) * envelope * 0.55
                samples.append(Int16(value * Double(Int16.max)))
            }
        }

        let dataByteCount = UInt32(samples.count * MemoryLayout<Int16>.size)
        var data = Data()
        data.append(contentsOf: Array("RIFF".utf8))
        appendLittleEndian(UInt32(36) + dataByteCount, to: &data)
        data.append(contentsOf: Array("WAVE".utf8))
        data.append(contentsOf: Array("fmt ".utf8))
        appendLittleEndian(UInt32(16), to: &data)
        appendLittleEndian(UInt16(1), to: &data)
        appendLittleEndian(UInt16(1), to: &data)
        appendLittleEndian(UInt32(sampleRate), to: &data)
        appendLittleEndian(UInt32(sampleRate * 2), to: &data)
        appendLittleEndian(UInt16(2), to: &data)
        appendLittleEndian(UInt16(16), to: &data)
        data.append(contentsOf: Array("data".utf8))
        appendLittleEndian(dataByteCount, to: &data)

        for sample in samples {
            appendLittleEndian(sample, to: &data)
        }

        return data
    }

    private func appendLittleEndian<T: FixedWidthInteger>(
        _ value: T,
        to data: inout Data
    ) {
        var littleEndianValue = value.littleEndian
        Swift.withUnsafeBytes(of: &littleEndianValue) { bytes in
            data.append(contentsOf: bytes)
        }
    }
}
