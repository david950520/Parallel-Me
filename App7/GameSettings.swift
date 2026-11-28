import Foundation
import Observation

@MainActor
@Observable
final class GameSettings {
    private enum Key {
        static let completionAnimationEnabled = "completionAnimationEnabled"
        static let soundEffectsEnabled = "soundEffectsEnabled"
        static let musicEnabled = "musicEnabled"
    }

    var completionAnimationEnabled: Bool {
        didSet {
            UserDefaults.standard.set(
                completionAnimationEnabled,
                forKey: Key.completionAnimationEnabled
            )
        }
    }

    var soundEffectsEnabled: Bool {
        didSet {
            UserDefaults.standard.set(
                soundEffectsEnabled,
                forKey: Key.soundEffectsEnabled
            )
        }
    }

    var musicEnabled: Bool {
        didSet {
            UserDefaults.standard.set(
                musicEnabled,
                forKey: Key.musicEnabled
            )
        }
    }

    init(userDefaults: UserDefaults = .standard) {
        completionAnimationEnabled =
            userDefaults.object(forKey: Key.completionAnimationEnabled) as? Bool ?? true
        soundEffectsEnabled =
            userDefaults.object(forKey: Key.soundEffectsEnabled) as? Bool ?? true
        musicEnabled =
            userDefaults.object(forKey: Key.musicEnabled) as? Bool ?? true
    }
}
