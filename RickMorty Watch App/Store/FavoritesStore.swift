//
//  FavoritesStore.swift
//  RickMorty
//
//  Created by Weeraphot Bumbaugh on 11/4/25.
//
import Foundation
import SwiftUI

@MainActor
final class FavoritesStore: ObservableObject {
    @AppStorage("favoriteCharacterIDs") private var characterIDsData: Data = Data()
    @AppStorage("favoriteEpisodeIDs") private var episodeIDsData: Data = Data()

    @Published private(set) var favoriteCharacterIDs: Set<Int> = []
    @Published private(set) var favoriteEpisodeIDs: Set<Int> = []

    init() {
        favoriteCharacterIDs = decodeSet(from: characterIDsData)
        favoriteEpisodeIDs = decodeSet(from: episodeIDsData)
    }

    func toggleCharacter(_ id: Int) {
        if favoriteCharacterIDs.contains(id) { favoriteCharacterIDs.remove(id) } else { favoriteCharacterIDs.insert(id) }
        characterIDsData = encodeSet(favoriteCharacterIDs)
    }

    func toggleEpisode(_ id: Int) {
        if favoriteEpisodeIDs.contains(id) { favoriteEpisodeIDs.remove(id) } else { favoriteEpisodeIDs.insert(id) }
        episodeIDsData = encodeSet(favoriteEpisodeIDs)
    }

    func isFavoriteCharacter(_ id: Int) -> Bool { favoriteCharacterIDs.contains(id) }
    func isFavoriteEpisode(_ id: Int) -> Bool { favoriteEpisodeIDs.contains(id) }

    private func decodeSet(from data: Data) -> Set<Int> {
        (try? JSONDecoder().decode(Set<Int>.self, from: data)).map(Set.init) ?? []
    }
    private func encodeSet(_ set: Set<Int>) -> Data {
        (try? JSONEncoder().encode(Array(set))) ?? Data()
    }
}
