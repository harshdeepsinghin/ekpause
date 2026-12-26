import Foundation

/// Size and presentation mode of the break card. Raw values are persisted in
/// preferences, so keep them stable.
public enum BreakCardSize: String, CaseIterable, Hashable, Sendable {
    case compact
    case standard
    case large
    case fullScreenDim
    case fullScreenTakeover

    public static let fallback: BreakCardSize = .standard

    /// Unknown or missing stored values fall back to the calm default card.
    public init(storedValue: String?) {
        guard let storedValue, let value = BreakCardSize(rawValue: storedValue) else {
            self = .fallback
            return
        }
        self = value
    }

    public var isFullScreen: Bool {
        self == .fullScreenDim || self == .fullScreenTakeover
    }
}
