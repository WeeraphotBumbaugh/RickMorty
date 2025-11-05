//
//  CharactersStore.swift
//  RickMorty
//
//  Created by Weeraphot Bumbaugh on 10/25/25.
//
import Foundation

@MainActor
final class CharactersStore: ObservableObject {
    @Published var characters: [RMCharacter] = []
    @Published var isInitialLoading = false
    @Published var isLoadingPage = false
    @Published var reachedEnd = false
    @Published var messageError: String?

    private var page = 1

    func initialLoad() async {
        if !characters.isEmpty { return }
        isInitialLoading = true
        defer { isInitialLoading = false }
        await loadNextPage()
    }

    func refresh() async {
        page = 1
        reachedEnd = false
        characters.removeAll()
        messageError = nil
        await loadNextPage()
    }

    func loadMoreIfNeeded(current item: RMCharacter?) async {
        guard let item else {
            await loadNextPage()
            return
        }
        let thresholdIndex = characters.index(characters.endIndex, offsetBy: -4)
        if characters.firstIndex(where: { $0.id == item.id }) == thresholdIndex {
            await loadNextPage()
        }
    }

    func loadNextPage() async {
        guard !isLoadingPage, !reachedEnd else { return }
        isLoadingPage = true
        defer { isLoadingPage = false }
        do {
            let response = try await RickAndMortyAPI.fetchCharacters(page: page)
            if response.results.isEmpty { reachedEnd = true; return }
            characters += response.results
            reachedEnd = (response.info.next == nil)
            page += 1
            messageError = nil
        } catch {
            messageError = error.localizedDescription
        }
    }
}
