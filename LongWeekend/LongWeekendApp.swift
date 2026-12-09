//
//  LongWeekendApp.swift
//  LongWeekend
//
//  Created by Toni Torbarac on 09.12.2026..
//

import SwiftUI
import SwiftData

@main
struct LongWeekendApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Trip.self)
    }
}
