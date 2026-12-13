//
//  WeatherServiceError.swift
//  LongWeekend
//
//  Created by Toni Torbarac on 13.12.2026..
//

import Foundation

enum WeatherServiceError: Error {
    case invalidURL
    case invalidResponse
}

struct WeatherService {
    func fetchForecast(
        latitude: Double,
        longitude: Double,
        startDate: Date,
        endDate: Date
    ) async throws -> WeatherForecast {
        var components = URLComponents(
            string: "https://api.open-meteo.com/v1/forecast"
        )

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = "yyyy-MM-dd"

        components?.queryItems = [
            URLQueryItem(
                name: "latitude",
                value: String(latitude)
            ),
            URLQueryItem(
                name: "longitude",
                value: String(longitude)
            ),
            URLQueryItem(
                name: "daily",
                value: "weather_code,temperature_2m_max,temperature_2m_min"
            ),
            URLQueryItem(
                name: "timezone",
                value: "auto"
            ),
            URLQueryItem(
                name: "start_date",
                value: formatter.string(from: startDate)
            ),
            URLQueryItem(
                name: "end_date",
                value: formatter.string(from: endDate)
            )
        ]

        guard let url = components?.url else {
            throw WeatherServiceError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(
            from: url
        )

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw WeatherServiceError.invalidResponse
        }

        return try JSONDecoder().decode(
            WeatherForecast.self,
            from: data
        )
    }
}
