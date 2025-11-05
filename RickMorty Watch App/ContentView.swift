//
//  ContentView.swift
//  RickMorty Watch App
//
//  Created by Weeraphot Bumbaugh on 10/25/25.
//
import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            NavigationStack {
                CharactersGridView()
                    .navigationTitle("Characters")
            }
            .tabItem { Label("Chars", systemImage: "person.3") }

            NavigationStack {
                EpisodesListView()
                    .navigationTitle("Episodes")
            }
            .tabItem { Label("Episodes", systemImage: "film") }

            NavigationStack {
                QuoteView()
                    .navigationTitle("Quotes")
            }
            .tabItem { Label("Quotes", systemImage: "quote.bubble") }
        }
    }
}

#Preview { ContentView() }
