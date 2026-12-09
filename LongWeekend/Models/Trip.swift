//
//  Trip.swift
//  LongWeekend
//
//  Created by Toni Torbarac on 09.12.2026..
//

import Foundation
import SwiftData

@Model
final class Trip {
    var id: UUID
    var title: String
    var destination: String
    var latitude: Double
    var longitude: Double
    var startDate: Date
    var endDate: Date
    var leaveDaysUsed: Int
    var note: String?
    
    init(title: String, destination: String, latitude: Double, longitude: Double, startDate: Date, endDate: Date, leaveDaysUsed: Int, note: String? = nil) {
        self.id = UUID()
        self.title = title
        self.destination = destination
        self.latitude = latitude
        self.longitude = longitude
        self.startDate = startDate
        self.endDate = endDate
        self.leaveDaysUsed = leaveDaysUsed
        self.note = note
    }
}
