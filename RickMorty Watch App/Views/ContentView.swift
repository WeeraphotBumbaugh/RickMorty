//
//  ContentView.swift
//  RickMorty Watch App
//
import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            NavigationStack { DashboardView().navigationTitle("Dashboard") }
                .tabItem { Label("Dash", systemImage: "gauge") }

            NavigationStack { MediaView().navigationTitle("Media") }
                .tabItem { Label("Media", systemImage: "photo") }

            NavigationStack {
                CharactersGridView().navigationTitle("Characters")
            }
            .tabItem { Label("Chars", systemImage: "person.3") }

            NavigationStack {
                EpisodesListView().navigationTitle("Episodes")
            }
            .tabItem { Label("Episodes", systemImage: "film") }

            NavigationStack {
                QuoteView().navigationTitle("Quotes")
            }
            .tabItem { Label("Quotes", systemImage: "quote.bubble") }
        }
    }
}

#Preview { ContentView() }
