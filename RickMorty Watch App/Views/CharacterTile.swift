//
//  CharacterTile.swift
//  RickMorty
//
//  Created by Weeraphot Bumbaugh on 10/25/25.
//
import SwiftUI

struct CharacterTile: View {
    let character: RMCharacter

    var body: some View {
        VStack(spacing: 4) {
            AsyncImage(url: URL(string: character.image ?? "")) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: 70, height: 70)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                case .empty:
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(.secondary.opacity(0.2))
                        ProgressView()
                    }
                    .frame(width: 70, height: 70)
                case .failure:
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(.secondary.opacity(0.2))
                        Image(systemName: "photo")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                    }
                    .frame(width: 70, height: 70)
                @unknown default:
                    Color.clear.frame(width: 70, height: 70)
                }
            }
            Text(character.name)
                .font(.caption2)
                .lineLimit(1)
                .frame(maxWidth: 70)
        }
        .frame(maxWidth: 70)
    }
}
