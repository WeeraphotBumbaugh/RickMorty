//
//  Model.swift
//  RickMorty
//
//  Created by Weeraphot Bumbaugh on 10/25/25.
//
import Foundation

struct RMCharacter: Decodable, Identifiable, Hashable {
    let id: Int
    let name: String
    let image: String?
    let species: String?
    let status: String
    let origin: Origin?

    struct Origin: Decodable, Hashable {
        let name: String
        let url: String?
    }

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (lhs: RMCharacter, rhs: RMCharacter) -> Bool { lhs.id == rhs.id }
}

struct CharactersResponse: Decodable {
    let info: Info
    let results: [RMCharacter]

    struct Info: Decodable {
        let count: Int
        let pages: Int
        let next: String?
        let prev: String?
    }
}

struct RMEpisode: Decodable, Identifiable, Hashable {
    let id: Int
    let name: String
    let air_date: String
    let episode: String

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (lhs: RMEpisode, rhs: RMEpisode) -> Bool { lhs.id == rhs.id }
}

struct EpisodesResponse: Decodable {
    let info: CharactersResponse.Info
    let results: [RMEpisode]
}

extension Array {
    func index(_ i: Index, offsetBy n: Int) -> Index {
        index(i, offsetBy: n, limitedBy: endIndex) ?? endIndex
    }
}
