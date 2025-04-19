//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import SwiftUI
import SwiftData

struct DeckListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.alertsManager) var alertsManager: AlertsManager
    
    @Query private var items: [Deck]
    
    @State
    var showImportDeck: Bool = false
    
    var body: some View {
        NavigationSplitView {
            List {
                ForEach(items) { deck in
                    NavigationLink {
                        DeckDetailView(deck: deck)
                    } label: {
                        DeckListItemView(deck: deck)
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
        } detail: {
            Text("Select an item")
        }
        .sheet(isPresented: $showImportDeck) {
            ImportDeckView(isPresented: $showImportDeck)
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
                    print(error)
                }
            }
        }
    }
}
