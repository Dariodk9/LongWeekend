//
//  TripsView.swift
//  LongWeekend
//
//  Created by Toni Torbarac on 09.12.2026..
//

import SwiftUI
import SwiftData
import Defaults

struct TripsView: View {
    @Environment(\.modelContext) private var modelContext

    @Default(.yearlyLeaveDays) private var yearlyLeaveDays

    @Query(sort: \Trip.startDate) private var trips: [Trip]

    @State private var showingAddTrip = false
    @State private var tripToDelete: Trip?
    @State private var showingDeleteConfirmation = false

    private var upcomingTrips: [Trip] {
        let today = Calendar.current.startOfDay(for: Date())

        return trips.filter {
            $0.endDate >= today
        }
    }

    private var pastTrips: [Trip] {
        let today = Calendar.current.startOfDay(for: Date())

        return trips.filter {
            $0.endDate < today
        }
        .reversed()
    }

    private var usedLeaveDays: Int {
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())

        return trips.filter {
            calendar.component(.year, from: $0.startDate)
                == currentYear
        }
        .reduce(0) {
            $0 + $1.leaveDaysUsed
        }
    }

    private var remainingLeaveDays: Int {
        yearlyLeaveDays - usedLeaveDays
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    PageHeader(
                        title: "Your adventures",
                        subtitle: "Every great trip starts with a plan.",
                        icon: "airplane"
                    )
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                }
                Section("Annual Leave") {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("\(remainingLeaveDays)")
                            .font(.largeTitle.bold())
                            .foregroundStyle(
                                remainingLeaveDays < 0
                                ? Color.red
                                : Color.teal
                            )

                        Text("Leave days remaining this year")
                            .foregroundStyle(.secondary)

                        ProgressView(
                            value: Double(
                                min(usedLeaveDays, yearlyLeaveDays)
                            ),
                            total: Double(max(yearlyLeaveDays, 1))
                        )
                        .tint(AppTheme.primary)

                        Text(
                            "\(usedLeaveDays) of \(yearlyLeaveDays) days used"
                        )
                        .font(.caption)
                    }
                    .padding(.vertical, 8)
                }

                if trips.isEmpty {
                    ContentUnavailableView(
                        "No Trips Yet",
                        systemImage: "suitcase",
                        description: Text(
                            "Tap the plus button to plan your first trip."
                        )
                    )
                }

                if !upcomingTrips.isEmpty {
                    Section("Upcoming Trips") {
                        ForEach(upcomingTrips) { trip in
                            NavigationLink {
                                TripDetailView(trip: trip)
                            } label: {
                                tripRow(trip)
                            }
                        }
                    }
                }

                if !pastTrips.isEmpty {
                    Section("Past Trips") {
                        ForEach(pastTrips) { trip in
                            NavigationLink {
                                TripDetailView(trip: trip)
                            } label: {
                                tripRow(trip)
                            }
                        }
                    }
                }
            }
            .navigationTitle("My Trips")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddTrip = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add Trip")
                }
            }
            .sheet(isPresented: $showingAddTrip) {
                AddTripView()
            }
            .confirmationDialog(
                "Delete this trip?",
                isPresented: $showingDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("Delete Trip", role: .destructive) {
                    if let tripToDelete {
                        modelContext.delete(tripToDelete)
                    }

                    tripToDelete = nil
                }

                Button("Cancel", role: .cancel) {
                    tripToDelete = nil
                }
            }
        }
    }

    private func tripRow(_ trip: Trip) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(trip.title)
                .font(.headline)

            Label(
                trip.destination,
                systemImage: "mappin.circle"
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)

            Text(
                "\(trip.startDate.formatted(date: .abbreviated, time: .omitted)) - \(trip.endDate.formatted(date: .abbreviated, time: .omitted))"
            )
            .font(.caption)

            Text("\(trip.leaveDaysUsed) leave days")
                .font(.caption.bold())
                .foregroundStyle(AppTheme.primary)
        }
        .padding(.vertical, 6)
        .swipeActions {
            Button(role: .destructive) {
                tripToDelete = trip
                showingDeleteConfirmation = true
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}
