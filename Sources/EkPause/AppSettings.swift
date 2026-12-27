import Foundation
import EkPauseCore

final class AppSettings {
    static let shared = AppSettings()

    private let defaults: UserDefaults

    private init() {
        defaults = AppDefaults.shared
        defaults.register(defaults: [
            Keys.intervalMinutes: 20.0,
            Keys.restSeconds: 20.0,
            Keys.headsUpSeconds: 10.0,
            Keys.snoozeSeconds: 120.0,
            Keys.idleResetSeconds: 300.0,
            Keys.longBreakEvery: 4,
            Keys.longBreakMinutes: 5.0,
            Keys.showMenuBarCountdown: true,
            Keys.strictMode: false,
            Keys.suppressCalls: true,
            Keys.suppressFullscreenMedia: true,
            Keys.soundEnabled: true,
            Keys.alertSound: AlertSound.glass.rawValue,
            Keys.breakCardSize: BreakCardSize.standard.rawValue,
            Keys.soundVolume: 1.0,
            Keys.hasSeenWelcome: false,
            Keys.pausedUntil: 0.0,
        ])
    }

    private enum Keys {
        static let intervalMinutes = "intervalMinutes"
        static let restSeconds = "restSeconds"
        static let headsUpSeconds = "headsUpSeconds"
        static let snoozeSeconds = "snoozeSeconds"
        static let idleResetSeconds = "idleResetSeconds"
        static let longBreakEvery = "longBreakEvery"
        static let longBreakMinutes = "longBreakMinutes"
        static let showMenuBarCountdown = "showMenuBarCountdown"
        static let strictMode = "strictMode"
        static let suppressCalls = "suppressCalls"
        static let suppressFullscreenMedia = "suppressFullscreenMedia"
        static let soundEnabled = "soundEnabled"
        static let alertSound = "alertSound"
        static let previousAlertSound = "previousAlertSound"
        static let breakCardSize = "breakCardSize"
        static let soundVolume = "soundVolume"
        static let hasSeenWelcome = "hasSeenWelcome"
        static let pausedUntil = "pausedUntil"
    }

    var intervalMinutes: Double {
        get { max(1, defaults.double(forKey: Keys.intervalMinutes)) }
        set { defaults.set(newValue, forKey: Keys.intervalMinutes) }
    }

    var restSeconds: Double {
        get { max(5, defaults.double(forKey: Keys.restSeconds)) }
        set { defaults.set(newValue, forKey: Keys.restSeconds) }
    }

    var headsUpSeconds: Double {
        get { max(0, defaults.double(forKey: Keys.headsUpSeconds)) }
        set { defaults.set(newValue, forKey: Keys.headsUpSeconds) }
    }

    var snoozeSeconds: Double {
        get { max(10, defaults.double(forKey: Keys.snoozeSeconds)) }
        set { defaults.set(newValue, forKey: Keys.snoozeSeconds) }
    }

    var idleResetSeconds: Double {
        get { max(60, defaults.double(forKey: Keys.idleResetSeconds)) }
        set { defaults.set(newValue, forKey: Keys.idleResetSeconds) }
    }

    var longBreakEvery: Int {
        get { max(0, defaults.integer(forKey: Keys.longBreakEvery)) }
        set { defaults.set(newValue, forKey: Keys.longBreakEvery) }
    }

    var longBreakMinutes: Double {
        get { max(1, defaults.double(forKey: Keys.longBreakMinutes)) }
        set { defaults.set(newValue, forKey: Keys.longBreakMinutes) }
    }

    var showMenuBarCountdown: Bool {
        get {
            if defaults.object(forKey: Keys.showMenuBarCountdown) == nil { return true }
            return defaults.bool(forKey: Keys.showMenuBarCountdown)
        }
        set { defaults.set(newValue, forKey: Keys.showMenuBarCountdown) }
    }

    var strictMode: Bool {
        get { defaults.bool(forKey: Keys.strictMode) }
        set { defaults.set(newValue, forKey: Keys.strictMode) }
    }

    var suppressCalls: Bool {
        get { defaults.bool(forKey: Keys.suppressCalls) }
        set { defaults.set(newValue, forKey: Keys.suppressCalls) }
    }

    var suppressFullscreenMedia: Bool {
        get { defaults.bool(forKey: Keys.suppressFullscreenMedia) }
        set { defaults.set(newValue, forKey: Keys.suppressFullscreenMedia) }
    }

    var soundEnabled: Bool {
        get { defaults.bool(forKey: Keys.soundEnabled) }
        set { defaults.set(newValue, forKey: Keys.soundEnabled) }
    }

    var alertSound: AlertSound {
        get {
            if let raw = defaults.string(forKey: Keys.alertSound),
               let sound = AlertSound(rawValue: raw) {
                return sound
            }
            return AlertSound.fallback
        }
        set { defaults.set(newValue.rawValue, forKey: Keys.alertSound) }
    }

    /// The sound that was saved before the current one, shown as "Previous" in Settings.
    /// Unknown stored values are ignored.
    var previousAlertSound: AlertSound? {
        get {
            guard let raw = defaults.string(forKey: Keys.previousAlertSound) else { return nil }
            return AlertSound(rawValue: raw)
        }
        set {
            if let newValue {
                defaults.set(newValue.rawValue, forKey: Keys.previousAlertSound)
            } else {
                defaults.removeObject(forKey: Keys.previousAlertSound)
            }
        }
    }

    var breakCardSize: BreakCardSize {
        get { BreakCardSize(storedValue: defaults.string(forKey: Keys.breakCardSize)) }
        set { defaults.set(newValue.rawValue, forKey: Keys.breakCardSize) }
    }

    /// Single commit path for choosing an alert sound. Only an explicit choice
    /// reaches this; browsing in the picker previews without saving.
    func selectAlertSound(_ sound: AlertSound) {
        var preferences = SoundPreferences(
            selected: alertSound,
            previous: previousAlertSound,
            isEnabled: soundEnabled
        )
        preferences.select(sound)
        alertSound = preferences.selection.selected
        previousAlertSound = preferences.selection.previousIfDistinct
        soundEnabled = preferences.isEnabled
    }

    var soundVolume: Double {
        get {
            guard defaults.object(forKey: Keys.soundVolume) != nil else { return 1.0 }
            return min(1.0, max(0.0, defaults.double(forKey: Keys.soundVolume)))
        }
        set { defaults.set(min(1.0, max(0.0, newValue)), forKey: Keys.soundVolume) }
    }

    var hasSeenWelcome: Bool {
        get { defaults.bool(forKey: Keys.hasSeenWelcome) }
        set { defaults.set(newValue, forKey: Keys.hasSeenWelcome) }
    }

    var pausedUntil: Date? {
        get {
            let stamp = defaults.double(forKey: Keys.pausedUntil)
            guard stamp > 0 else { return nil }
            let date = Date(timeIntervalSince1970: stamp)
            return date > Date() ? date : nil
        }
        set {
            defaults.set(newValue?.timeIntervalSince1970 ?? 0.0, forKey: Keys.pausedUntil)
        }
    }

    var config: BreakConfig {
        BreakConfig(
            interval: intervalMinutes * 60,
            restDuration: restSeconds,
            headsUp: headsUpSeconds,
            snooze: snoozeSeconds,
            idleReset: idleResetSeconds,
            longBreakEvery: longBreakEvery,
            longBreakDuration: longBreakMinutes * 60
        )
    }
}
