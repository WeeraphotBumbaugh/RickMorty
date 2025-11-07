//
//  CharacterDetailView.swift
//  RickMorty
//
import SwiftUI
import WatchKit

struct CharacterDetailView: View {
    @EnvironmentObject private var favorites: FavoritesStore
    @EnvironmentObject private var media: MediaStore
    let character: RMCharacter

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                AsyncImage(url: URL(string: character.image ?? "")) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    case .empty:
                        ProgressView()
                    case .failure:
                        Image(systemName: "photo")
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(height: 120)

                VStack(alignment: .leading, spacing: 4) {
                    Text(character.name).font(.headline)
                    if let species = character.species { Text(species).font(.caption).foregroundStyle(.secondary) }
                    Text("Status: \(character.status)").font(.caption2)
                    Text("Origin: \(character.origin?.name ?? "Unknown")").font(.caption2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                HStack {
                    Button(favorites.isFavoriteCharacter(character.id) ? "Unfavorite" : "Favorite") {
                        favorites.toggleCharacter(character.id)
                        WKInterfaceDevice.current().play(.success)
                    }
                    .buttonStyle(.bordered)

                    Button("Save Image") {
                        Task { await media.saveImage(fromURL: character.image) }
                    }
                    .buttonStyle(.bordered)
                }
            }
            .padding(.horizontal, 8)
        }
    }
}
