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
    @Environment(GlobalAlertManager.self) private var globalAlertManager
    @Environment(\.modelContext) private var modelContext
    @State var player: AVPlayer?
    
    // Editing properties
    @State private var showRenamePrompt = false
    @State private var showDeleteConfirm = false
    @State private var newDeckName: String = ""

    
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
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button("Add card", action: addCard)
                    Button("Rename deck", action: renameDeck)
                    Button("Delete", role: .destructive, action: deleteDeck)
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .alert("Rename Deck", isPresented: $showRenamePrompt, actions: {
            TextField("Deck Name", text: $newDeckName)
            Button("Save", action: {
                deck.name = newDeckName
            })
            Button("Cancel", role: .cancel) { }
        })

        .alert("Delete Deck?", isPresented: $showDeleteConfirm) {
            Button("Delete", role: .destructive) {
                modelContext.delete(deck)
                do {
                    try modelContext.save()
                    navigationManager.pop()
                } catch {
                    globalAlertManager.error(error.localizedDescription)
                }
                showDeleteConfirm = false
            }
            Button("Cancel", role: .cancel) { }
        }
        .navigationTitle(deck.name)
    }
    
    func renameDeck() {
        newDeckName = deck.name
        showRenamePrompt = true
    }

    func deleteDeck() {
        showDeleteConfirm = true
    }
    
    func addCard() {
        let newCard = Flashcard(frontFace: .init(token: ""),
                            backFace: .init(token: ""),
                            deck: deck,
                            fsrsInfo: .init())
        
        navigationManager.navigate(to: .editableCardDetail(newCard, deck))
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
