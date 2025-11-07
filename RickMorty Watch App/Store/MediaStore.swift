//
//  MediaStore.swift
//  RickMorty
//
//  Saves/downscales images from the Rick & Morty API into local storage
//
import Foundation
import SwiftUI

struct SavedMediaItem: Identifiable, Hashable {
    let id: UUID
    let filename: String
    let date: Date
}

@MainActor
final class MediaStore: ObservableObject {
    @Published private(set) var items: [SavedMediaItem] = []

    private var dir: URL {
        let d = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent("SavedMedia", isDirectory: true)
        if !FileManager.default.fileExists(atPath: d.path) {
            try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
        }
        return d
    }

    init() {
        reload()
    }

    func saveImage(fromURL urlString: String?) async {
        guard let s = urlString, let url = URL(string: s) else { return }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let downsized = ImageDownscaler.downscale(data: data, maxDimension: 300) ?? data
            let name = "img_\(UUID().uuidString.prefix(8)).jpg"
            let path = dir.appendingPathComponent(name)
            try downsized.write(to: path, options: .atomic)
            items.insert(SavedMediaItem(id: UUID(), filename: name, date: Date()), at: 0)
            Notifier.shared.notify(title: "Photo saved", body: "Image cached to gallery.")
        } catch { }
    }

    func loadImage(_ item: SavedMediaItem) -> UIImage? {
        let p = dir.appendingPathComponent(item.filename)
        guard let data = try? Data(contentsOf: p) else { return nil }
        return UIImage(data: data)
    }

    func delete(_ indexSet: IndexSet) {
        for idx in indexSet {
            let item = items[idx]
            let p = dir.appendingPathComponent(item.filename)
            try? FileManager.default.removeItem(at: p)
        }
        items.remove(atOffsets: indexSet)
    }

    func reload() {
        let files = (try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: [.creationDateKey])) ?? []
        items = files.compactMap { url in
            let attrs = try? url.resourceValues(forKeys: [.creationDateKey])
            return SavedMediaItem(id: UUID(), filename: url.lastPathComponent, date: attrs?.creationDate ?? Date())
        }.sorted(by: { $0.date > $1.date })
    }
}
