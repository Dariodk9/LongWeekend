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

    var body: some View {
        NavigationStack {
            Form {
                Section("Country") {
                    Picker("Country", selection: $selectedCountry) {
                        Text("Croatia").tag("HR")
                        Text("Italy").tag("IT")
                        Text("Germany").tag("DE")
                        Text("Austria").tag("AT")
                        Text("Slovenia").tag("SI")
                    }
                }

                Section("Annual Leave") {
                    Stepper(
                        "Leave days: \(yearlyLeaveDays)",
                        value: $yearlyLeaveDays,
                        in: 0...60
                    )
                }

                Section("About") {
                    LabeledContent("Application", value: "LongWeekend")
                    LabeledContent("Version", value: "1.0")
                }
            }
            .navigationTitle("Settings")
        }
    }
}
