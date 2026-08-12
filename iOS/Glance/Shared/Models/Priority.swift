import SwiftUI

/// Task urgency. Stored as an `Int` on the SwiftData model so that adding
/// cases later never invalidates an existing store.
enum Priority: Int, Codable, CaseIterable, Identifiable, Sendable {
    case none = 0
    case low = 1
    case medium = 2
    case high = 3

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .none: "No priority"
        case .low: "Low"
        case .medium: "Medium"
        case .high: "High"
        }
    }

    /// `!`, `!!`, `!!!` — the shorthand used in dense Lock Screen layouts.
    var flagText: String {
        switch self {
        case .none: ""
        case .low: "!"
        case .medium: "!!"
        case .high: "!!!"
        }
    }

    var symbolName: String {
        switch self {
        case .none: "circle"
        case .low: "flag"
        case .medium: "flag.fill"
        case .high: "exclamationmark.triangle.fill"
        }
    }

    var tint: Color {
        switch self {
        case .none: .secondary
        case .low: .blue
        case .medium: .orange
        case .high: .red
        }
    }
}
