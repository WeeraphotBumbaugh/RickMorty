//
//  RickMortyApp.swift
//  RickMorty Watch App
//
//  Created by Weeraphot Bumbaugh on 10/25/25.
//
import SwiftUI

@main
struct RickMorty_Watch_AppApp: App {
    @StateObject private var characters = CharactersStore()
    @StateObject private var episodes = EpisodesStore()
    @StateObject private var favorites = FavoritesStore()

    init() {
        // Lightweight URLCache for watchOS
        let mem = 8 * 1024 * 1024
        let disk = 32 * 1024 * 1024
        URLCache.shared = URLCache(memoryCapacity: mem, diskCapacity: disk)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(characters)
                .environmentObject(episodes)
                .environmentObject(favorites)
        }
    }
}
