//
//  Country.swift
//  LongWeekend
//
//  Created by Toni Torbarac on 09.12.2026..
//

import Foundation

struct Country: Codable, Identifiable {
    let countryCode: String
    let name: String
    
    var id: String {
        countryCode
    }
}
