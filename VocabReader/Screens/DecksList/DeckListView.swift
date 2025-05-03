//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import SwiftUI
import SwiftData

struct DeckListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(GlobalAlertManager.self) var globalAlertManager
    @Environment(NavigationManager.self) private var navigationManager
    @Environment(DeckDataManager.self) var deckDataManager

    @Query private var items: [LocalDeck]
    
    @State
    var showImportDeck: Bool = false
    
    @State
    var stagedForDeletion: IndexSet?
    
    var body: some View {
        List {
            ForEach(items) { deck in
                DeckListItemView(deck: deck)
                    .onTapGesture {
                    navigationManager.navigate(to: .deckDetail(deck))
                }
            }
            .onDelete(perform: deleteDecks)
        }
        .navigationSplitViewColumnWidth(min: 180, ideal: 200)
        .navigationTitle("Decks")
        .toolbar {
            ToolbarItem {   
                Button(action: importDeck) {
                    Label("Import Deck", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showImportDeck) {
            ImportDeckView(isPresented: $showImportDeck)
        }
        .alert("Delete deck?", isPresented: .init(get: { stagedForDeletion != nil}, set: { if !$0 { stagedForDeletion = nil } })) {
            Button("Cancel") {
                stagedForDeletion = nil
            }
            Button("Delete", role: .destructive) {
                guard let stagedForDeletion else { fatalError() }
                deleteDecks(offsets: stagedForDeletion)
            }
        }
    }
    
    func importDeck() {
        showImportDeck = true
    }

    private func deleteDecks(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(items[index])
                do {
                    let mediaURL = items[index].mediaLibURL
                    try modelContext.save()
                    try FileManager.default.removeItem(at: mediaURL)
                } catch {
                    globalAlertManager.error("\(error.localizedDescription)")
                }
            }
        }
    }
}
