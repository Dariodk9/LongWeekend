//
//  HolidaysView.swift
//  LongWeekend
//
//  Created by Toni Torbarac on 09.12.2026..
//

import SwiftUI
import Defaults

struct HolidaysView: View {
    @Default(.selectedCountry) private var selectedCountry

    @State private var holidays: [Holiday] = []
    @State private var selectedYear = 2027
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let service = HolidayService()

    private var groupedMonths: [String] {
        Array(Set(holidays.map {
            String($0.date.prefix(7))
        })).sorted()
    }

    private var nextHoliday: Holiday? {
        holidays
            .sorted { $0.date < $1.date }
            .first {
                (DateHelpers.daysUntil($0.date) ?? -1) >= 0
            }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    PageHeader(
                        title: "Your next escape",
                        subtitle: "Make the most of your days off.",
                        icon: "sun.horizon.fill"
                    )
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                }
                Section {
                    Picker("Year", selection: $selectedYear) {
                        ForEach(2026...2030, id: \.self) { year in
                            Text(String(year)).tag(year)
                        }
                    }

                    LabeledContent(
                        "Country",
                        value: selectedCountry
                    )
                }

                if isLoading {
                    ProgressView("Loading holidays...")
                }

                if let errorMessage {
                    Section {
                        Label(
                            errorMessage,
                            systemImage: "wifi.slash"
                        )
                        .foregroundStyle(.secondary)

                        Button("Try Again") {
                            Task {
                                await loadHolidays()
                            }
                        }
                    }
                }

                if let nextHoliday {
                    Section("Next Holiday") {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(nextHoliday.localName)
                                .font(.title2.bold())

                            Text(
                                DateHelpers.formatted(
                                    nextHoliday.date
                                )
                            )

                            if let days = DateHelpers.daysUntil(
                                nextHoliday.date
                            ) {
                                Text(
                                    days == 0
                                    ? "Today"
                                    : "\(days) days remaining"
                                )
                                .font(.headline)
                                .foregroundStyle(AppTheme.primary)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }

                ForEach(groupedMonths, id: \.self) { month in
                    let monthHolidays = holidays.filter {
                        $0.date.hasPrefix(month)
                    }

                    Section(
                        DateHelpers.monthName(month + "-01")
                    ) {
                        ForEach(monthHolidays) { holiday in
                            VStack(alignment: .leading, spacing: 5) {
                                Text(holiday.localName)
                                    .font(.headline)

                                Text(holiday.name)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)

                                Text(
                                    DateHelpers.formatted(
                                        holiday.date
                                    )
                                )
                                .font(.caption)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .navigationTitle("Holidays")
            .task(id: "\(selectedCountry)-\(selectedYear)") {
                await loadHolidays()
            }
            .refreshable {
                await loadHolidays()
            }
        }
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
            holidays = try await service.fetchHolidays(
                year: selectedYear,
                countryCode: selectedCountry
            )
            .sorted { $0.date < $1.date }
        } catch {
            if !Task.isCancelled {
                errorMessage = "Unable to load holidays. Check your internet connection."
            }
        }
    }
}
