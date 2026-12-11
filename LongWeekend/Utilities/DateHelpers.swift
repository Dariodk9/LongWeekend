//
//  DateHelpers.swift
//  LongWeekend
//
//  Created by Toni Torbarac on 11.12.2026..
//

import Foundation

enum DateHelpers {
    static func parse(_ value: String) -> Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = "yyyy-MM-dd"

        return formatter.date(from: value)
    }

    static func formatted(_ value: String) -> String {
        guard let date = parse(value) else {
            return value
        }

        return date.formatted(
            .dateTime.day().month(.wide).year()
        )
    }

    static func monthName(_ value: String) -> String {
        guard let date = parse(value) else {
            return "Unknown"
        }

        return date.formatted(.dateTime.month(.wide))
    }

    static func daysUntil(_ value: String) -> Int? {
        guard let date = parse(value) else {
            return nil
        }

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let target = calendar.startOfDay(for: date)

        return calendar.dateComponents(
            [.day],
            from: today,
            to: target
        ).day
    }
}
