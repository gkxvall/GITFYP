//
//  DateFormatterHelper.swift
//  GITFYP
//

import Foundation

enum DateFormatterHelper {
    static let githubAPIDateFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()

    static func relativeString(for date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: .now)
    }

    static func compactNumber(_ value: Int) -> String {
        let number = Double(value)

        switch abs(value) {
        case 1_000_000...:
            return String(format: number.truncatingRemainder(dividingBy: 1_000_000) == 0 ? "%.0fm" : "%.1fm", number / 1_000_000)
        case 1_000...:
            return String(format: number.truncatingRemainder(dividingBy: 1_000) == 0 ? "%.0fk" : "%.1fk", number / 1_000)
        default:
            return value.formatted()
        }
    }

    static func githubQueryDate(monthsBack: Int = 18) -> String {
        let date = Calendar.current.date(byAdding: .month, value: -monthsBack, to: .now) ?? .now
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter.string(from: date)
    }
}
