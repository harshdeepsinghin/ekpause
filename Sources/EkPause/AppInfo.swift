import Foundation

/// Central product metadata. Keeping the display name and identifiers here makes version bumps
/// and UI copy a one-place change.
enum AppInfo {
    static let displayName = "EkPause"
    /// Legacy EyePause bundle ID, intentionally kept so preferences, login-item registration,
    /// and daily stats survive the rebrand.
    static let bundleID = "com.eyepause.app"

    static let releasesURLString = "https://github.com/harshdeepsinghin/ekpause/releases/latest"
    static var releasesURL: URL { URL(string: releasesURLString)! }

    // Fallbacks keep `swift run EkPause --version` informative when there is no app bundle.
    // Keep these in sync with Support/Info.plist.
    static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.3.0"
    }

    static var build: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "7"
    }

    static var versionString: String {
        "Version \(version) (\(build))"
    }
}
