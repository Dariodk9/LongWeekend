//
//  TripDetailsView.swift
//  LongWeekend
//
//  Created by Toni Torbarac on 13.12.2026..
//

import SwiftUI
import SwiftData
import MapKit

struct TripDetailView: View {
    let trip: Trip
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var showingDeleteConfirmation = false

    @State private var forecast: WeatherForecast?
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let weatherService = WeatherService()

    private var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(
            latitude: trip.latitude,
            longitude: trip.longitude
        )
    }

    private var today: Date {
        Calendar.current.startOfDay(for: Date())
    }

    private var forecastLimit: Date {
        Calendar.current.date(
            byAdding: .day,
            value: 15,
            to: today
        ) ?? today
    }

    private var forecastAvailable: Bool {
        trip.startDate <= forecastLimit
        && trip.endDate >= today
    }

    private var tripDuration: Int {
        let calendar = Calendar.current

        return (calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: trip.startDate),
            to: calendar.startOfDay(for: trip.endDate)
        ).day ?? 0) + 1
    }

    var body: some View {
        List {
            Section("Destination") {
                Label(
                    trip.destination,
                    systemImage: "mappin.circle.fill"
                )
                .font(.headline)

                Map(
                    initialPosition: .region(
                        MKCoordinateRegion(
                            center: coordinate,
                            span: MKCoordinateSpan(
                                latitudeDelta: 0.1,
                                longitudeDelta: 0.1
                            )
                        )
                    )
                ) {
                    Marker(
                        trip.destination,
                        coordinate: coordinate
                    )
                    .tint(AppTheme.primary)
                }
                .frame(height: 220)
                .clipShape(
                    RoundedRectangle(cornerRadius: 16)
                )
            }

            Section("Trip Information") {
                LabeledContent(
                    "Start Date",
                    value: trip.startDate.formatted(
                        date: .abbreviated,
                        time: .omitted
                    )
                )

                LabeledContent(
                    "End Date",
                    value: trip.endDate.formatted(
                        date: .abbreviated,
                        time: .omitted
                    )
                )

                LabeledContent(
                    "Duration",
                    value: "\(tripDuration) days"
                )

                LabeledContent(
                    "Annual Leave",
                    value: "\(trip.leaveDaysUsed) days"
                )
            }

            if let note = trip.note, !note.isEmpty {
                Section("Notes") {
                    Text(note)
                }
            }

            Section("Weather Forecast") {
                if trip.endDate < today {
                    Text("This trip has already ended.")
                        .foregroundStyle(.secondary)

                } else if !forecastAvailable {
                    Label(
                        "Forecast available within 16 days of your trip.",
                        systemImage: "calendar.badge.clock"
                    )
                    .foregroundStyle(.secondary)

                } else if isLoading {
                    ProgressView("Loading forecast...")

                } else if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.secondary)

                    Button("Try Again") {
                        Task {
                            await loadWeather()
                        }
                    }

                } else if let forecast {
                    let daily = forecast.daily

                    let count = [
                        daily.time.count,
                        daily.weatherCode.count,
                        daily.temperatureMax.count,
                        daily.temperatureMin.count
                    ].min() ?? 0

                    ForEach(0..<count, id: \.self) { index in
                        weatherRow(
                            date: daily.time[index],
                            code: daily.weatherCode[index],
                            minimum: daily.temperatureMin[index],
                            maximum: daily.temperatureMax[index]
                        )
                    }

                    if trip.endDate > forecastLimit {
                        Text("Only dates within the available forecast range are shown.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Link(
                        "Weather data by Open-Meteo",
                        destination: URL(
                            string: "https://open-meteo.com"
                        )!
                    )
                    .font(.caption)
                }
            }
            
            Section {
                Button(role: .destructive) {
                    showingDeleteConfirmation = true
                } label: {
                    Label("Delete Trip", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .navigationTitle(trip.title)
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(
            "Delete this trip?",
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete Trip", role: .destructive) {
                modelContext.delete(trip)

                do {
                    try modelContext.save()
                    dismiss()
                } catch {
                    modelContext.rollback()
                    errorMessage = "Unable to delete trip."
                }
            }

            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This trip will be permanently removed from your plans.")
        }
        .task {
            await loadWeather()
        }
        .refreshable {
            await loadWeather()
        }
    }

    private func weatherRow(
        date: String,
        code: Int,
        minimum: Double,
        maximum: Double
    ) -> some View {
        HStack(spacing: 14) {
            Image(
                systemName: WeatherHelpers.icon(for: code)
            )
            .font(.title2)
            .symbolRenderingMode(.multicolor)
            .frame(width: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(DateHelpers.formatted(date))
                    .font(.subheadline.bold())

                Text(WeatherHelpers.description(for: code))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing) {
                Text("\(Int(maximum.rounded()))°C")
                    .font(.headline)

                Text("\(Int(minimum.rounded()))°C")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 5)
    }

    @MainActor
    private func loadWeather() async {
        guard forecastAvailable else { return }

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            forecast = try await weatherService.fetchForecast(
                latitude: trip.latitude,
                longitude: trip.longitude,
                startDate: max(trip.startDate, today),
                endDate: min(trip.endDate, forecastLimit)
            )
        } catch {
            if !Task.isCancelled {
                errorMessage = "Unable to load weather forecast."
            }
        }
    }
}
