//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftUI
import AVFoundation
import Speech

struct DeckDetailView: View {
    
    @Bindable var deck: LocalDeck
    
    @Environment(NavigationManager.self) private var navigationManager
    @Environment(GlobalAlertManager.self) private var globalAlertManager
    @Environment(\.modelContext) private var modelContext
    @State var player: AVPlayer?
    
    // Editing properties
    @State private var showRenamePrompt = false
    @State private var showDeleteConfirm = false
    @State private var newDeckName: String = ""
    @State private var isUpdating: Bool = false
    
    var body: some View {
        VStack {

            List {
                if let lastSynced = deck.syncInfo?.lastSyncedAt {
                    Text("Last synced at: \(lastSynced.formatted())")
                        .font(.footnote)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)

                }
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
                    if !deck.isSyncedDeck {
                        HStack {
                            Image(systemName: "plus")
                            Button("Add card", action: addCard)
                        }
                    }
                    Button("Rename deck", action: renameDeck)
                    if deck.isSyncedDeck {
                        Button("Refresh", action: updateSyncedDeck)
                    }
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
    
    func updateSyncedDeck() {
        isUpdating = true
        Task {
            do {
                guard let syncInfo = deck.syncInfo,
                      let template = CSVToCardTemplate(rawValue: syncInfo.templateID),
                      let url = URL(string: syncInfo.syncURLString) else {
                    throw ErrorMessage("Missing sync info for deck \(deck.name)")
                }
                
                var existingByUUID = Dictionary(uniqueKeysWithValues: deck.cards.map { ($0.uuid, $0) })
                let (newCards, _) =  try await CardBuilder.buildCards(for: deck,
                                                                      selectedURL: url,
                                                                      deckDataSource: .googleSheetsCSV,
                                                                      selectedTemplate: template)
                for newCard in newCards {
                    if let existing = existingByUUID[newCard.uuid] {
                        existing.copyContentsOf(newCard)
                    } else {
                        existingByUUID[newCard.uuid] = newCard
                    }
                }
                deck.cards = Array(existingByUUID.values)
                deck.syncInfo?.lastSyncedAt = .init()
                try modelContext.save()
                isUpdating = false
            } catch {
                isUpdating = false
            }
        }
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
