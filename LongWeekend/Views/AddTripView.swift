//
//  AddTripView.swift
//  LongWeekend
//
//  Created by Toni Torbarac on 11.12.2026..
//

import SwiftUI
import SwiftData
import MapKit
import Defaults

struct AddTripView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Default(.selectedCountry) private var selectedCountry

    @State private var title = ""
    @State private var destination = ""
    @State private var note = ""

    @State private var startDate: Date
    @State private var endDate: Date

    @State private var latitude = 0.0
    @State private var longitude = 0.0
    @State private var hasSelectedDestination = false

    @State private var searchResults: [MKMapItem] = []
    @State private var isSearching = false
    @State private var isSaving = false

    @State private var leaveDaysUsed: Int?
    @State private var errorMessage: String?

    private let service = HolidayService()

    init(
        initialStartDate: Date = Date(),
        initialEndDate: Date = Date()
    ) {
        _startDate = State(initialValue: initialStartDate)
        _endDate = State(initialValue: initialEndDate)
    }

    private var canSave: Bool {
        !title.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty
        && hasSelectedDestination
        && startDate <= endDate
        && !isSaving
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Trip Information") {
                    TextField("Trip title", text: $title)

                    TextField(
                        "Search destination",
                        text: Binding(
                            get: { destination },
                            set: { newValue in
                                destination = newValue
                                hasSelectedDestination = false
                                searchResults = []
                            }
                        )
                    )

                    Button {
                        Task {
                            await searchDestination()
                        }
                    } label: {
                        Label(
                            "Search Location",
                            systemImage: "magnifyingglass"
                        )
                    }
                    .disabled(destination.isEmpty || isSearching)

                    if isSearching {
                        ProgressView("Searching...")
                    }

                    ForEach(
                        searchResults.indices,
                        id: \.self
                    ) { index in
                        let item = searchResults[index]

                        Button {
                            selectDestination(item)
                        } label: {
                            VStack(alignment: .leading) {
                                Text(item.name ?? "Unknown")

                                if let address = item.placemark.title {
                                    Text(address)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }

                    if hasSelectedDestination {
                        Label(
                            "Destination selected",
                            systemImage: "checkmark.circle.fill"
                        )
                        .foregroundStyle(.green)
                    }
                }

                Section("Travel Dates") {
                    DatePicker(
                        "Start Date",
                        selection: $startDate,
                        displayedComponents: .date
                    )
                    .onChange(of: startDate) {
                        if endDate < startDate {
                            endDate = startDate
                        }

                        leaveDaysUsed = nil
                    }

                    DatePicker(
                        "End Date",
                        selection: $endDate,
                        in: startDate...,
                        displayedComponents: .date
                    )
                    .onChange(of: endDate) {
                        leaveDaysUsed = nil
                    }
                }

                Section("Annual Leave") {
                    if let leaveDaysUsed {
                        LabeledContent(
                            "Leave days required",
                            value: String(leaveDaysUsed)
                        )
                    } else {
                        Text("Calculate the required leave days.")
                            .foregroundStyle(.secondary)
                    }

                    Button("Calculate Leave Days") {
                        Task {
                            do {
                                try await calculateLeaveDays()
                            } catch {
                                errorMessage = "Unable to calculate leave days. Check your internet connection."
                            }
                        }
                    }
                }

                Section("Notes") {
                    TextField(
                        "Optional notes",
                        text: $note,
                        axis: .vertical
                    )
                    .lineLimit(3...6)
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("New Trip")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task {
                            await saveTrip()
                        }
                    }
                    .disabled(!canSave)
                }
            }
        }
    }

    @MainActor
    private func searchDestination() async {
        isSearching = true
        errorMessage = nil

        defer {
            isSearching = false
        }

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = destination

        do {
            let response = try await MKLocalSearch(
                request: request
            ).start()

            searchResults = response.mapItems

            if searchResults.isEmpty {
                errorMessage = "No matching destinations found."
            }
        } catch {
            errorMessage = "Unable to search for destinations."
        }
    }

    private func selectDestination(_ item: MKMapItem) {
        destination = item.name ?? destination

        latitude = item.placemark.coordinate.latitude
        longitude = item.placemark.coordinate.longitude

        searchResults = []
        hasSelectedDestination = true
    }

    @MainActor
    private func calculateLeaveDays() async throws {
        errorMessage = nil

        let calendar = Calendar.current

        let firstYear = calendar.component(
            .year,
            from: startDate
        )

        let lastYear = calendar.component(
            .year,
            from: endDate
        )

        var holidays: [Holiday] = []

        for year in firstYear...lastYear {
            let result = try await service.fetchHolidays(
                year: year,
                countryCode: selectedCountry
            )

            holidays.append(contentsOf: result)
        }

        leaveDaysUsed = LeaveDayCalculator.calculate(
            from: startDate,
            to: endDate,
            holidays: holidays
        )
    }

    @MainActor
    private func saveTrip() async {
        isSaving = true

        defer {
            isSaving = false
        }

        do {
            try await calculateLeaveDays()

            let trip = Trip(
                title: title,
                destination: destination,
                latitude: latitude,
                longitude: longitude,
                startDate: startDate,
                endDate: endDate,
                leaveDaysUsed: leaveDaysUsed ?? 0,
                note: note.isEmpty ? nil : note
            )

            modelContext.insert(trip)

            do {
                try modelContext.save()
            } catch {
                modelContext.delete(trip)
                throw error
            }

            dismiss()
        } catch {
            errorMessage = "Unable to save trip. Please try again."
        }
    }
}
