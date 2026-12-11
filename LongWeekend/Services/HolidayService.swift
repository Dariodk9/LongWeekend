//
//  HolidayService.swift
//  LongWeekend
//
//  Created by Toni Torbarac on 11.12.2026..
//

import Foundation

enum HolidayServiceError: Error {
    case invalidURL
    case invalidResponse
}

struct HolidayService {
    private let baseURL = "https://date.nager.at/api/v3"

    private func fetch<T: Decodable>(
        endpoint: String
    ) async throws -> T {
        guard let url = URL(string: baseURL + endpoint) else {
            throw HolidayServiceError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(
            from: url
        )

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw HolidayServiceError.invalidResponse
        }

        return try JSONDecoder().decode(T.self, from: data)
    }

    func fetchHolidays(
        year: Int,
        countryCode: String
    ) async throws -> [Holiday] {
        try await fetch(
            endpoint: "/PublicHolidays/\(year)/\(countryCode)"
        )
    }

    func fetchLongWeekends(
        year: Int,
        countryCode: String
    ) async throws -> [LongWeekend] {
        try await fetch(
            endpoint: "/LongWeekend/\(year)/\(countryCode)"
        )
    }

    func fetchCountries() async throws -> [Country] {
        try await fetch(endpoint: "/AvailableCountries")
    }
}
