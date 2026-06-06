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

    static func githubQueryDate(monthsBack: Int = 18) -> String {
        let date = Calendar.current.date(byAdding: .month, value: -monthsBack, to: .now) ?? .now
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter.string(from: date)
    }
}
