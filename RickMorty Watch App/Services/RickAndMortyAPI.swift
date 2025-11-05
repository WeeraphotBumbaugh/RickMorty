//
//  RickAndMortyAPI.swift
//  RickMorty
//
//  Created by Weeraphot Bumbaugh on 10/25/25.
//
import Foundation

enum APIError: Error, LocalizedError {
    case badURL
    case decode
    case unknown
    case http(Int)

    var errorDescription: String? {
        switch self {
        case .badURL: return "Bad URL"
        case .decode: return "Decode error"
        case .unknown: return "Unknown error"
        case .http(let code): return "HTTP \(code)"
        }
    }
}

enum RickAndMortyAPI {
    static let baseURL = "https://rickandmortyapi.com/api"

    // Disk JSON cache per endpoint+page
    static func cachedFetch<T: Decodable>(_ type: T.Type, endpoint: String, page: Int?) async throws -> T {
        var comps = URLComponents(string: baseURL + "/" + endpoint)
        if let page { comps?.queryItems = [URLQueryItem(name: "page", value: String(page))] }
        guard let url = comps?.url else { throw APIError.badURL }

        // Simple cache key
        let key = "cache_\(endpoint)_\(page ?? 0).json"
        let cacheURL = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent(key)

        // Use on-disk cache if present
        if let data = try? Data(contentsOf: cacheURL), let decoded = try? JSONDecoder().decode(T.self, from: data) {
            return decoded
        }

        var req = URLRequest(url: url)
        req.cachePolicy = .returnCacheDataElseLoad
        let (data, resp) = try await URLSession.shared.data(for: req)
        guard let http = resp as? HTTPURLResponse else { throw APIError.unknown }
        guard (200...299).contains(http.statusCode) else { throw APIError.http(http.statusCode) }

        do {
            let decoded = try JSONDecoder().decode(T.self, from: data)
            try? data.write(to: cacheURL, options: [.atomic])
            return decoded
        } catch {
            throw APIError.decode
        }
    }

    static func fetchCharacters(page: Int) async throws -> CharactersResponse {
        try await cachedFetch(CharactersResponse.self, endpoint: "character", page: page)
    }

    static func fetchEpisodes(page: Int) async throws -> EpisodesResponse {
        try await cachedFetch(EpisodesResponse.self, endpoint: "episode", page: page)
    }
}
