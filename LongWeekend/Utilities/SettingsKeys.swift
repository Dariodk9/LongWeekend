//
//  SettingsKeys.swift
//  LongWeekend
//
//  Created by Toni Torbarac on 09.12.2026..
//

import Foundation
import Defaults

extension Defaults.Keys {
    static let selectedCountry = Key<String>("selected country", default: "HR")
    static let yearlyLeaveDays = Key<Int>("yearlyLeaveDays", default: 20)
}
