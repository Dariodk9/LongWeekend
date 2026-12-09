//
//  ContentView.swift
//  LongWeekend
//
//  Created by Toni Torbarac on 09.12.2026..
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            HolidaysView()
                .tabItem {
                    Label("Holidays", systemImage: "calendar.badge.clock")
                }

            LongWeekendsView()
                .tabItem {
                    Label("Weekends", systemImage: "mountain.2")
                }

            TripsView()
                .tabItem {
                    Label("Trips", systemImage: "suitcase")
                }

            CalendarView()
                .tabItem {
                    Label("Calendar", systemImage: "calendar")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
        }
        .tint(Color(red: 0.09, green: 0.35, blue: 0.31))
    }
}
