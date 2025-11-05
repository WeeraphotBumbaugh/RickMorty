//
//  EpisodesListView.swift
//  RickMorty
//
//  Created by Weeraphot Bumbaugh on 11/4/25.
//
import SwiftUI
import WatchKit

struct EpisodesListView: View {
    @EnvironmentObject private var store: EpisodesStore
    @EnvironmentObject private var favorites: FavoritesStore

    var body: some View {
        List {
            ForEach(store.episodes) { ep in
                NavigationLink(value: ep) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(ep.name).font(.footnote).lineLimit(1)
                            Text(ep.episode).font(.caption2).foregroundStyle(.secondary)
                        }
                        Spacer()
                        if favorites.isFavoriteEpisode(ep.id) {
                            Image(systemName: "star.fill").font(.caption2)
                        }
                    }
                }
                .onAppear { Task { await store.loadNext() } }
            }

            if store.isLoading {
                HStack { Spacer(); ProgressView(); Spacer() }
            }
        }
        .task { await store.initialLoad() }
        .navigationDestination(for: RMEpisode.self) { ep in
            EpisodeDetailView(episode: ep)
        }
        .overlay {
            if let msg = store.messageError, store.episodes.isEmpty {
                VStack(spacing: 6) {
                    Image(systemName: "exclamationmark.triangle")
                    Text(msg).font(.caption2).multilineTextAlignment(.center)
                    Button("Retry") { Task { await store.loadNext() } }
                }
                .padding()
            }
        }
    }
}

struct EpisodeDetailView: View {
    @EnvironmentObject private var favorites: FavoritesStore
    let episode: RMEpisode

    var body: some View {
        VStack(spacing: 8) {
            Text(episode.name).font(.headline).multilineTextAlignment(.center)
            Text(episode.episode).font(.caption2).foregroundStyle(.secondary)
            Text("Air date: \(episode.air_date)").font(.caption2)
            Button(favorites.isFavoriteEpisode(episode.id) ? "Unfavorite" : "Favorite") {
                favorites.toggleEpisode(episode.id)
                WKInterfaceDevice.current().play(.success)
            }
            .buttonStyle(.bordered)
        }
        .padding(.horizontal, 8)
    }
}
