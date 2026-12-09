//
//  Holiday.swift
//  LongWeekend
//
//  Created by Toni Torbarac on 09.12.2026..
//

import Foundation

struct Holiday: Codable, Identifiable {
    let date: String
    let localName: String
    let name: String
    let countryCode: String
    let global: Bool
    let countries: [String]?
    let types: [String]
    
    var id: String {
        "\(countryCode) - \(date) - \(name)"
    }
}
