//
//  LongWeekend.swift
//  LongWeekend
//
//  Created by Toni Torbarac on 09.12.2026..
//

import Foundation

struct LongWeekend: Codable, Identifiable {
    let startDate: String
    let endDate: String
    let dayCount: Int
    let needBridgeDay: Bool
    let bridgeDays: [String]?
    
    var id: String {
        "\(startDate) - \(endDate)"
    }
}
