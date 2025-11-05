//
//  EpisodesStore.swift
//  RickMorty
//
//  Created by Weeraphot Bumbaugh on 11/4/25.
//
import Foundation

@MainActor
final class EpisodesStore: ObservableObject {
    @Published var episodes: [RMEpisode] = []
    @Published var isLoading = false
    @Published var reachedEnd = false
    @Published var messageError: String?

    private var page = 1

    func initialLoad() async {
        if !episodes.isEmpty { return }
        await loadNext()
    }

    func loadNext() async {
        guard !isLoading, !reachedEnd else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let resp = try await RickAndMortyAPI.fetchEpisodes(page: page)
            episodes += resp.results
            reachedEnd = (resp.info.next == nil)
            page += 1
        } catch {
            messageError = error.localizedDescription
        }
    }
}
