//
//  WeatherHelpers.swift
//  LongWeekend
//
//  Created by Toni Torbarac on 13.12.2026..
//

import Foundation

enum WeatherHelpers {
    static func description(for code: Int) -> String {
        switch code {
        case 0:
            return "Clear sky"
        case 1...2:
            return "Partly cloudy"
        case 3:
            return "Overcast"
        case 45, 48:
            return "Fog"
        case 51...57:
            return "Drizzle"
        case 61...67:
            return "Rain"
        case 71...77:
            return "Snow"
        case 80...82:
            return "Rain showers"
        case 85, 86:
            return "Snow showers"
        case 95...99:
            return "Thunderstorm"
        default:
            return "Unknown conditions"
        }
    }

    static func icon(for code: Int) -> String {
        switch code {
        case 0:
            return "sun.max.fill"
        case 1...2:
            return "cloud.sun.fill"
        case 3:
            return "cloud.fill"
        case 45, 48:
            return "cloud.fog.fill"
        case 51...57:
            return "cloud.drizzle.fill"
        case 61...67, 80...82:
            return "cloud.rain.fill"
        case 71...77, 85, 86:
            return "cloud.snow.fill"
        case 95...99:
            return "cloud.bolt.rain.fill"
        default:
            return "questionmark.circle"
        }
    }
}
