//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftUI
import AVFoundation
import Speech

struct DeckDetailView: View {
    
    let deck: LocalDeck
    
    @Environment(NavigationManager.self) private var navigationManager
    @Environment(\.modelContext) private var modelContext
    @State var player: AVPlayer?
    
    var body: some View {
        VStack {
            List {
                Section {
                    NavigationLinkButton(label: "Cards (\(deck.cards.count))") {
                        navigationManager.navigate(to: .deckDetailCards(deck))
                    }
                }
                
                Section("Stats") {
                    ReviewDashboardView(cards: deck.cards)
                }
                
                Section("Review Configuration") {
                    DeckConfigurationsView(deck: deck)
                }
            }
            // Review Button.
            HStack {
                Button(action: {
                    navigationManager.navigate(to: .reviewDeck(deck))
                }) {
                    Text("Start Review")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .cornerRadius(10)
                }
                .padding()
            }
            .frame(maxWidth: .infinity)
            .background(Material.bar)
            .ignoresSafeArea(.all, edges: .bottom)
        }
        .navigationTitle(deck.name)
    }
}

extension NumberFormatter {
    static var integer: NumberFormatter {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter
    }
}
