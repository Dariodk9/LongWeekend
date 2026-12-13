//
//  CalendarView.swift
//  LongWeekend
//
//  Created by Toni Torbarac on 09.12.2026..
//

import SwiftUI
import SwiftData
import Defaults

struct CalendarView: View {
    @Default(.selectedCountry) private var selectedCountry
    @Query private var trips: [Trip]

    @State private var displayedMonth = Date()
    @State private var selectedDate = Date()
    @State private var holidays: [Holiday] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let service = HolidayService()

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 2
        return calendar
    }

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: 4),
        count: 7
    )

    private let weekdays = [
        "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"
    ]

    private var displayedYear: Int {
        calendar.component(.year, from: displayedMonth)
    }

    private var monthDays: [Date?] {
        guard let interval = calendar.dateInterval(
            of: .month,
            for: displayedMonth
        ),
        let range = calendar.range(
            of: .day,
            in: .month,
            for: displayedMonth
        ) else {
            return []
        }

        let firstWeekday = calendar.component(
            .weekday,
            from: interval.start
        )

        let offset = (
            firstWeekday - calendar.firstWeekday + 7
        ) % 7

        var days: [Date?] = Array(
            repeating: nil,
            count: offset
        )

        for day in range {
            days.append(
                calendar.date(
                    byAdding: .day,
                    value: day - 1,
                    to: interval.start
                )
            )
        }

        return days
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    PageHeader(
                        title: "Plan ahead",
                        subtitle: "See your holidays and trips together.",
                        icon: "calendar"
                    )

                    monthHeader

                    LazyVGrid(columns: columns, spacing: 8) {
                        ForEach(weekdays, id: \.self) { weekday in
                            Text(weekday)
                                .font(.caption.bold())
                                .foregroundStyle(.secondary)
                        }

                        ForEach(
                            monthDays.indices,
                            id: \.self
                        ) { index in
                            if let date = monthDays[index] {
                                dayCell(date)
                            } else {
                                Color.clear
                                    .frame(height: 48)
                            }
                        }
                    }

                    legend

                    Divider()

                    if isLoading {
                        ProgressView("Loading holidays...")
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Button("Try Again") {
                            Task {
                                await loadHolidays()
                            }
                        }
                    }

                    selectedDayDetails
                }
                .padding()
            }
            .navigationTitle("Calendar")
            .toolbar {
                Button("Today") {
                    displayedMonth = Date()
                    selectedDate = Date()
                }
            }
            .task(id: "\(selectedCountry)-\(displayedYear)") {
                await loadHolidays()
            }
        }
    }

    private var monthHeader: some View {
        HStack {
            Button {
                changeMonth(by: -1)
            } label: {
                Image(systemName: "chevron.left")
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Previous month")

            Spacer()

            Text(
                displayedMonth.formatted(
                    .dateTime.month(.wide).year()
                )
            )
            .font(.title2.bold())

            Spacer()

            Button {
                changeMonth(by: 1)
            } label: {
                Image(systemName: "chevron.right")
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Next month")
        }
    }

    private func dayCell(_ date: Date) -> some View {
        let isHoliday = !holidaysOn(date).isEmpty
        let isTrip = !tripsOn(date).isEmpty

        let isSelected = calendar.isDate(
            date,
            inSameDayAs: selectedDate
        )

        let isToday = calendar.isDateInToday(date)

        return Button {
            selectedDate = date
        } label: {
            VStack(spacing: 4) {
                Text(
                    String(calendar.component(.day, from: date))
                )
                .font(
                    isToday ? .headline : .subheadline
                )

                HStack(spacing: 3) {
                    if isHoliday {
                        Circle()
                            .fill(AppTheme.sand)
                            .frame(width: 6, height: 6)
                    }

                    if isTrip {
                        Circle()
                            .fill(AppTheme.primary)
                            .frame(width: 6, height: 6)
                    }
                }
                .frame(height: 6)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .foregroundStyle(Color.primary)
            .background {
                RoundedRectangle(cornerRadius: 10)
                    .fill(
                        isSelected
                        ? AppTheme.sage.opacity(0.20)
                        : Color.clear
                    )
            }
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(
                        isToday ? Color.teal : Color.clear,
                        lineWidth: 2
                    )
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            date.formatted(date: .complete, time: .omitted)
        )
        .accessibilityValue(
            "\(holidaysOn(date).count) holidays, \(tripsOn(date).count) trips"
        )
    }

    private var legend: some View {
        HStack(spacing: 20) {
            Label {
                Text("Holiday")
            } icon: {
                Circle()
                    .fill(AppTheme.sand)
                    .frame(width: 9, height: 9)
            }

            Label {
                Text("Trip")
            } icon: {
                Circle()
                    .fill(AppTheme.primary)
                    .frame(width: 9, height: 9)
            }
        }
        .font(.caption)
    }

    private var selectedDayDetails: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(
                selectedDate.formatted(
                    date: .complete,
                    time: .omitted
                )
            )
            .font(.headline)

            let dayHolidays = holidaysOn(selectedDate)
            let dayTrips = tripsOn(selectedDate)

            if dayHolidays.isEmpty && dayTrips.isEmpty {
                Text("Nothing planned for this day.")
                    .foregroundStyle(.secondary)
            }

            ForEach(dayHolidays) { holiday in
                Label(
                    holiday.localName,
                    systemImage: "calendar"
                )
                .foregroundStyle(.orange)
            }

            ForEach(dayTrips) { trip in
                NavigationLink {
                    TripDetailView(trip: trip)
                } label: {
                    Label(
                        trip.title,
                        systemImage: "suitcase.fill"
                    )
                    .foregroundStyle(AppTheme.primary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func holidaysOn(_ date: Date) -> [Holiday] {
        holidays.filter { holiday in
            guard let holidayDate = DateHelpers.parse(
                holiday.date
            ) else {
                return false
            }

            return calendar.isDate(
                date,
                inSameDayAs: holidayDate
            )
        }
    }

    private func tripsOn(_ date: Date) -> [Trip] {
        let day = calendar.startOfDay(for: date)

        return trips.filter { trip in
            day >= calendar.startOfDay(for: trip.startDate)
            && day <= calendar.startOfDay(for: trip.endDate)
        }
    }

    private func changeMonth(by value: Int) {
        guard let newMonth = calendar.date(
            byAdding: .month,
            value: value,
            to: displayedMonth
        ) else {
            return
        }

        displayedMonth = newMonth

        selectedDate = calendar.dateInterval(
            of: .month,
            for: newMonth
        )?.start ?? newMonth
    }

    @MainActor
    private func loadHolidays() async {
        isLoading = true
        errorMessage = nil
        holidays = []

        defer {
            isLoading = false
        }

        do {
            let result = try await service.fetchHolidays(
                year: displayedYear,
                countryCode: selectedCountry
            )

            guard !Task.isCancelled else { return }

            holidays = result
        } catch {
            if !Task.isCancelled {
                errorMessage = "Unable to load public holidays."
            }
        }
    }
}
