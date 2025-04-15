//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.alertsManager) var alertsManager: AlertsManager
    
    @Query private var items: [Deck]
    
    @State
    var showImportDeck: Bool = false
    
    var body: some View {
        NavigationSplitView {
            Text("title")
                .onAppear() {
//                    let docsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
//                    print(docsDir)
//                    
//                    for url in try! FileManager.default.contentsOfDirectory(at: docsDir, includingPropertiesForKeys: nil) {
//                        print("removing: \(url)")
//                        try! FileManager.default.removeItem(at: url)
//                    }
                }
            List {
                ForEach(items) { item in
                    NavigationLink {
                        DeckDetailView(deck: item)
                    } label: {
                        VStack {
                            Text("\(item.name)")
                                .font(.headline)
                            
                            Text("\(item.timestamp, format: Date.FormatStyle(date: .numeric, time: .standard))")
                                .font(.footnote)
                        }
                    }
                }
                .onDelete(perform: deleteDecks)
            }
            .navigationSplitViewColumnWidth(min: 180, ideal: 200)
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

//    private func addDeck() {
//        withAnimation {
//            let newDeck = Deck(name: "Unknown")
//            modelContext.insert(newDeck)
//        }
//    }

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
