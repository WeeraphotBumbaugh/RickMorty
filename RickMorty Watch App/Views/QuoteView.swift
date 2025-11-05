//
//  QuoteView.swift
//  RickMorty
//
//  Created by Weeraphot Bumbaugh on 11/4/25.
//
import SwiftUI

struct QuoteView: View {
    @State private var quote = QuotesProvider.random()

    var body: some View {
        VStack(spacing: 10) {
            Text("Random Quote")
                .font(.headline)
            Text(quote.text)
                .font(.footnote)
                .multilineTextAlignment(.center)
            Text("— \(quote.author)")
                .font(.caption2)
                .foregroundStyle(.secondary)
            Button("New Quote") { quote = QuotesProvider.random() }
                .buttonStyle(.bordered)
        }
        .padding(.horizontal, 8)
    }
}

enum QuotesProvider {
    struct Quote { let text: String; let author: String }
    static let quotes: [Quote] = [
        .init(text: "Wubba lubba dub-dub!", author: "Rick"),
        .init(text: "Nobody exists on purpose. Nobody belongs anywhere. Everybody’s gonna die. Come watch TV.", author: "Morty"),
        .init(text: "What, so everyone’s supposed to sleep every single night now?", author: "Rick"),
        .init(text: "Get your shit together.", author: "Morty"),
        .init(text: "I turned myself into a pickle, Morty!", author: "Rick")
    ]
    static func random() -> Quote { quotes.randomElement() ?? quotes[0] }
}
