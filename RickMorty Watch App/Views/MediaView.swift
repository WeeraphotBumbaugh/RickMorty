//
//  MediaView.swift
//  RickMorty
//
import SwiftUI

struct MediaView: View {
    @EnvironmentObject private var media: MediaStore

    var body: some View {
        VStack(spacing: 8) {
            if media.items.isEmpty {
                Text("No saved images yet")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            } else {
                List {
                    ForEach(media.items) { item in
                        HStack(spacing: 8) {
                            if let img = media.loadImage(item) {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 44, height: 44)
                                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            } else {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(.secondary.opacity(0.2))
                                    .frame(width: 44, height: 44)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.filename).font(.caption2).lineLimit(1)
                                Text(item.date, style: .time).font(.caption2).foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                    }
                    .onDelete(perform: media.delete)
                }
            }
            Text("Save images from a character's detail screen.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
        }
        .padding(.horizontal, 6)
        .navigationTitle("Media")
        .onAppear { media.reload() }
    }
}
