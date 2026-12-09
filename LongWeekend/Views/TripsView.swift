//
//  TripsView.swift
//  LongWeekend
//
//  Created by Toni Torbarac on 09.12.2026..
//

import SwiftUI
import SwiftData

struct TripsView: View {
    @Query(sort: \Trip.startDate) private var trips: [Trip]
    var body: some View {
        NavigationStack {
            List {
                ForEach(trips) {
                    trip in Text(trip.title)
                }
            }
            .navigationTitle("My trips")
            .overlay {
                if trips.isEmpty {
                    ContentUnavailableView("No trips yet", systemImage: "suitcase", description: Text("Your planned trips will appear here."))
                }
            }
        }
    }
}
