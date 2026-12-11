//
//  LeaveDayCalculator.swift
//  LongWeekend
//
//  Created by Toni Torbarac on 11.12.2026..
//

import Foundation

enum LeaveDayCalculator {
    static func calculate(
        from startDate: Date,
        to endDate: Date,
        holidays: [Holiday]
    ) -> Int {
        let calendar = Calendar.current

        let start = calendar.startOfDay(for: startDate)
        let end = calendar.startOfDay(for: endDate)

        guard start <= end else {
            return 0
        }

        let holidayDates = Set(
            holidays
                .filter { $0.global }
                .compactMap { DateHelpers.parse($0.date) }
                .map { calendar.startOfDay(for: $0) }
        )

        var currentDate = start
        var leaveDays = 0

        while currentDate <= end {
            let isWeekend = calendar.isDateInWeekend(
                currentDate
            )

            let isHoliday = holidayDates.contains(
                currentDate
            )

            if !isWeekend && !isHoliday {
                leaveDays += 1
            }

            guard let nextDate = calendar.date(
                byAdding: .day,
                value: 1,
                to: currentDate
            ) else {
                break
            }

            currentDate = nextDate
        }

        return leaveDays
    }
}
