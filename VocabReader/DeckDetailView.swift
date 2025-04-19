//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftUI
import AVFoundation
import Speech

struct DeckDetailView: View {
    let deck: Deck
    @State var reviewConfigs: ReviewConfigs = .init(reviewMode: .shuffled,
                                                    numberOfCards: 10,
                                                    cardOrientation: .backToFront)
    
    @Environment(\.modelContext) private var modelContext
    @State var player: AVPlayer?
    
    var body: some View {
        VStack {
            HStack {
                NavigationLink(destination: {
                    ReviewDeckView(deck: deck,
                                   reviewConfigs: reviewConfigs)
                }, label: {
                    Image(systemName: "play")
                })
            }
            List {
                ForEach(deck.cards ?? [], id: \.id) { card in
                    CardListItemView(card: card)
                        .onTapGesture {
                            if let backAudioURL = card.backAudioFileURL {
                                do {
                                    
                                } catch {
                                    
                                }
                            }
                        }
                }
            }
        }
    }
}


struct CardListItemView: View {
    let card: Card
    
    var body: some View {
        VStack {
            Text(card.front ?? "")
            Text(" / ")
            Text(card.back ?? "")

            if let backAudioURL = card.backAudioFileURL,
               FileManager.default.fileExists(atPath: backAudioURL.relativePath) {
                Button(action: {
                    AVPlayer(url: backAudioURL).play()
                }, label: {
                    Image(systemName: "play")
                })
            }
        }
    }
}
