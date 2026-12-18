//
//  PeakService.swift
//  Biik
//
//  Created by Балнур on 19.12.2026.
//

import Foundation

protocol PeakServiceProtocol {
    func loadLocalPeaks() throws -> [Peak]
    func fetchPeaks() async throws -> [Peak]
}

enum PeakServiceError: LocalizedError {
    case fileNotFound
    case invalidResponse
    case serverError(Int)
    case emptyResponse

    var errorDescription: String? {
        switch self {
        case .fileNotFound:
            return "Local peaks.json file was not found."

        case .invalidResponse:
            return "Invalid server response."

        case .serverError(let status):
            return "Server returned HTTP \(status)."

        case .emptyResponse:
            return "No peaks were found."
        }
    }
}

final class PeakService: PeakServiceProtocol {

    func loadLocalPeaks() throws -> [Peak] {
        guard let url = Bundle.main.url(
            forResource: "peaks",
            withExtension: "json"
        ) else {
            throw PeakServiceError.fileNotFound
        }

        let data = try Data(contentsOf: url)

        let response = try JSONDecoder().decode(
            PeakResponse.self,
            from: data
        )

        print("LOCAL DATA SUCCESS!")
        print("Total peaks: \(response.elements.count)")

        return response.elements
    }

    func fetchPeaks() async throws -> [Peak] {

        let url = URL(
            string: "https://overpass-api.de/api/interpreter"
        )!

        let query = """
        [out:json][timeout:30];
        area["ISO3166-1"="KZ"]["admin_level"="2"]->.kazakhstan;
        node["natural"="peak"]["name"](area.kazakhstan);
        out body;
        """

        var components = URLComponents()
        components.queryItems = [
            URLQueryItem(name: "data", value: query)
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 45
        request.setValue(
            "application/x-www-form-urlencoded",
            forHTTPHeaderField: "Content-Type"
        )

        request.httpBody = components.percentEncodedQuery?
            .data(using: .utf8)

        let (data, response) = try await URLSession.shared.data(
            for: request
        )

        guard let http = response as? HTTPURLResponse else {
            throw PeakServiceError.invalidResponse
        }

        print("HTTP STATUS: \(http.statusCode)")

        guard (200...299).contains(http.statusCode) else {
            throw PeakServiceError.serverError(http.statusCode)
        }

        let result = try JSONDecoder().decode(
            PeakResponse.self,
            from: data
        )

        guard !result.elements.isEmpty else {
            throw PeakServiceError.emptyResponse
        }

        return result.elements
    }
}
