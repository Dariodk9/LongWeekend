//
//  SettingsView.swift
//  LongWeekend
//
//  Created by Toni Torbarac on 09.12.2026..
//

import SwiftUI
import Defaults

struct SettingsView: View {
    @Default(.selectedCountry) private var selectedCountry
    @Default(.yearlyLeaveDays) private var yearlyLeaveDays

    @State private var countries: [Country] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let service = HolidayService()

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    PageHeader(
                        title: "Make it yours",
                        subtitle: "Customize your travel planning.",
                        icon: "gearshape.fill"
                    )
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                }
                Section("Country") {
                    if isLoading {
                        ProgressView("Loading countries...")
                    }

                    Picker("Country", selection: $selectedCountry) {
                        if !countries.contains(where: {
                            $0.countryCode == selectedCountry
                        }) {
                            Text(selectedCountry)
                                .tag(selectedCountry)
                        }

                        ForEach(countries) { country in
                            Text(country.name)
                                .tag(country.countryCode)
                        }
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Button("Try Again") {
                            Task {
                                await loadCountries()
                            }
                        }
                    }
                }

                Section("Annual Leave") {
                    Stepper(
                        "Leave days: \(yearlyLeaveDays)",
                        value: $yearlyLeaveDays,
                        in: 0...60
                    )

                    Text("Set the number of annual leave days available to you.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("About") {
                    LabeledContent(
                        "Application",
                        value: "LongWeekend"
                    )

                    LabeledContent("Version", value: "1.0")

                    Link(
                        "Holiday Data - Nager.Date",
                        destination: URL(string: "https://date.nager.at")!
                    )
                }
            }
            .navigationTitle("Settings")
            .task {
                if countries.isEmpty {
                    await loadCountries()
                }
            }
        }
    }

    @MainActor
    private func loadCountries() async {
        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            countries = try await service.fetchCountries()
                .sorted { $0.name < $1.name }
        } catch {
            if !Task.isCancelled {
                errorMessage = "Unable to load available countries."
            }
        }
    }
}
