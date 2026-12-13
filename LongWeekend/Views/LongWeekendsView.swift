//
//  LongWeekendsView.swift
//  LongWeekend
//
//  Created by Toni Torbarac on 09.12.2026..
//

import SwiftUI
import Defaults

struct LongWeekendsView: View {
    @Default(.selectedCountry) private var selectedCountry

    @State private var weekends: [LongWeekend] = []
    @State private var selectedYear = 2027
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var selectedWeekend: LongWeekend?

    private let service = HolidayService()

    var body: some View {
        NavigationStack {
            List {
                Section {
                    PageHeader(
                        title: "More time away",
                        subtitle: "Discover your next long weekend.",
                        icon: "mountain.2.fill"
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

                    LabeledContent("Country", value: selectedCountry)
                }

                if isLoading {
                    ProgressView("Loading long weekends...")
                }

                if let errorMessage {
                    Section {
                        Label(errorMessage, systemImage: "wifi.slash")

                        Button("Try Again") {
                            Task {
                                await loadWeekends()
                            }
                        }
                    }
                }

                if weekends.isEmpty && !isLoading && errorMessage == nil {
                    ContentUnavailableView(
                        "No Long Weekends",
                        systemImage: "calendar",
                        description: Text("Try selecting another year or country.")
                    )
                }

                ForEach(weekends) { weekend in
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label(
                                "\(weekend.dayCount) days off",
                                systemImage: "calendar"
                            )
                            .font(.headline)

                            Spacer()

                            Image(systemName: "mountain.2.fill")
                                .foregroundStyle(AppTheme.primary)
                        }

                        Text(
                            "\(DateHelpers.formatted(weekend.startDate)) - \(DateHelpers.formatted(weekend.endDate))"
                        )
                        .font(.subheadline)

                        if weekend.needBridgeDay {
                            Label(
                                "Bridge day required",
                                systemImage: "exclamationmark.calendar"
                            )
                            .foregroundStyle(.orange)

                            ForEach(
                                weekend.bridgeDays ?? [],
                                id: \.self
                            ) { day in
                                Text(DateHelpers.formatted(day))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        } else {
                            Label(
                                "No leave days needed",
                                systemImage: "checkmark.circle.fill"
                            )
                            .foregroundStyle(.green)
                        }

                        Button {
                            selectedWeekend = weekend
                        } label: {
                            Label("Plan a Trip", systemImage: "airplane")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding(.vertical, 10)
                }
            }
            .navigationTitle("Long Weekends")
            .task(id: "\(selectedCountry)-\(selectedYear)") {
                await loadWeekends()
            }
            .refreshable {
                await loadWeekends()
            }
            .sheet(item: $selectedWeekend) { weekend in
                AddTripView(
                    initialStartDate: DateHelpers.parse(
                        weekend.startDate
                    ) ?? Date(),
                    initialEndDate: DateHelpers.parse(
                        weekend.endDate
                    ) ?? Date()
                )
            }
        }
    }

    @MainActor
    private func loadWeekends() async {
        isLoading = true
        errorMessage = nil
        weekends = []

        defer {
            isLoading = false
        }

        do {
            let result = try await service.fetchLongWeekends(
                year: selectedYear,
                countryCode: selectedCountry
            )

            guard !Task.isCancelled else { return }

            weekends = result.sorted {
                $0.startDate < $1.startDate
            }
        } catch {
            if !Task.isCancelled {
                errorMessage = "Unable to load long weekends."
            }
        }
    }
}
