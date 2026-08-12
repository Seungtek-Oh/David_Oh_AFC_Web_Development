import Foundation
import SwiftUI

extension Date {
    var isToday: Bool { Calendar.current.isDateInToday(self) }
    var isTomorrow: Bool { Calendar.current.isDateInTomorrow(self) }

    /// "9:30 AM" — respects the user's 12/24-hour setting.
    var shortTime: String {
        formatted(date: .omitted, time: .shortened)
    }

    /// "Today", "Tomorrow", "Mon 14 Apr" — the label used in section headers.
    var agendaDayLabel: String {
        if isToday { return "Today" }
        if isTomorrow { return "Tomorrow" }
        if Calendar.current.isDateInYesterday(self) { return "Yesterday" }
        return formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
    }

    /// "in 20m", "2h ago" — compact relative time for dense widget rows.
    var compactRelative: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: .now)
    }
}

extension Color {
    /// Builds a colour from a `RRGGBB` or `#RRGGBB` string. Falls back to the
    /// accent colour rather than failing, since these strings come from
    /// calendar providers we do not control.
    init(hex: String?) {
        guard let hex else {
            self = .accentColor
            return
        }
        var cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleaned.hasPrefix("#") { cleaned.removeFirst() }
        guard cleaned.count == 6, let value = UInt32(cleaned, radix: 16) else {
            self = .accentColor
            return
        }
        self = Color(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }
}
