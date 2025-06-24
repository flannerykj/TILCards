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
    
    @State var isCreatingNewDeck: DeckImportSource? = nil
    @State var stagedForDeletion: IndexSet?
    
    var showImportDeckModel: Binding<Bool> {
        .init(get: {
            isCreatingNewDeck != nil
        }, set: {
            if !$0 {
                isCreatingNewDeck = nil
            }
        })
    }
    
    var body: some View {
        if items.isEmpty {
            VStack(alignment: .leading) {
                Text("No decks")
            }
        }
        List {

            ForEach(items) { deck in
                DeckListItemView(deck: deck)
                    .onTapGesture {
                    navigationManager.navigate(to: .deckDetail(deck))
                }
            }
            .onDelete(perform: confirmDeleteDecks)
        }
        .navigationSplitViewColumnWidth(min: 180, ideal: 200)
        .navigationTitle("Decks")
        .toolbar {
                            ToolbarItem(placement: .primaryAction) {
                                Menu {
                                    ForEach(DeckImportSource.allCases, id: \.rawValue) { source in
                                        Button(source.title) {
                                            isCreatingNewDeck = source
                                        }
                                    }
                                } label: {
                                    Image(systemName: "plus")
                                        .imageScale(.large)
                                }
                            }
                        }
        .sheet(isPresented: showImportDeckModel) {
            ImportDeckView(deckDataSource: isCreatingNewDeck!, isPresented: showImportDeckModel)
        }
        .alert("Delete deck?", isPresented: .init(get: { stagedForDeletion != nil}, set: { if !$0 { stagedForDeletion = nil } })) {
            Button("Delete", role: .destructive) {
                guard let stagedForDeletion else { fatalError() }
                deleteDecks(offsets: stagedForDeletion)
            }
        }
    }
    
    private func confirmDeleteDecks(offsets: IndexSet) {
        stagedForDeletion = offsets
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
