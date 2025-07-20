
//
//  Created by Flannery Jefferson on 2/2/25.
//


import SwiftUI
import SwiftData

struct DeckListView: View, ErrorPresenting {
    
    @Environment(\.modelContext) private var modelContext
    @Environment(GlobalAlertManager.self) var globalAlertManager
    @Environment(NavigationManager.self) private var navigationManager
    
    @Query private var _decks: [LocalDeck]
    @Query private var _folders: [DeckFolder]

    @State var stagedForDeletion: IndexSet?
    @State var creatingNewDeckFromSource: DeckImportSource? = nil
    @State var searchQuery: String = ""
    @State var newFolderName: String? = nil

    var items: [HomeItem] {
        let all = _decks.map { HomeItem.deck($0) } + _folders.map { HomeItem.folder($0) }
            .sorted(by: {
                $0.createdAt < $1.createdAt
            })
        
        if searchQuery.isEmpty {
            return all
        }
        return all.filter {
            $0.searchTargets.contains(searchQuery.lowercased())
        }
    }
    
    var body: some View {
        List {
            if items.isEmpty {
                Text(searchQuery.isEmpty ? "No decks" : "No matches")
                    .listRowBackground(Color.clear)
                    .font(.footnote)
            }
            
            ForEach(items) { item in
                switch item {
                case .deck(let deck):
                    
                    DeckListItemView(deck: deck)
                        .onTapGesture {
                            navigationManager.navigate(to: .deckDetail(deck))
                        }
                case .folder(let folder):
                    FolderListItemView(folder: folder)
                }
            }
            .onDelete(perform: confirmDeleteDecks)
        }
        .task {
            do {
                let url = URL(string: "https://drive.google.com/drive/folders/1dZtw33Qk3j1R_6IPQlhvOIheobzEXH-l?usp=sharing")
                let (data, _) = try await URLSession.shared.data(from: url!)
                let jsonObject = try JSONSerialization.jsonObject(with: data, options: [])

                if let jsonDict = jsonObject as? [String: Any] {
                    // Use your dictionary
                    print(jsonDict)
                    
                } else {
                    print("Data is not a dictionary")
                }

            } catch {
                print("Error: ", error.localizedDescription)
                
            }
            
        }
        .searchable(text: $searchQuery)
        .navigationSplitViewColumnWidth(min: 180, ideal: 200)
        .navigationTitle("Decks")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    ForEach(DeckImportSource.allCases, id: \.rawValue) { source in
                        Button(action: {
                            creatingNewDeckFromSource = source
                        }) {
                            Label(source.title, systemImage: "")
                        }
                    }
                    
                    Button(action: {
                        newFolderName = "New folder"
                    }) {
                        Label("Create Folder", systemImage: "folder")
                    }
                    
                } label: {
                    Image(systemName: "plus")
                        .imageScale(.large)
                }
            }
        }
        .sheet(isPresented: $creatingNewDeckFromSource.notNil()) {
            ImportDeckView(deckDataSource: creatingNewDeckFromSource!, isPresented: $creatingNewDeckFromSource.notNil())
        }
        .alert("Create folder", isPresented: $newFolderName.notNil()) {
            
            TextField("Deck Name", text: $newFolderName.emptyIfNil)
          
            Button("Save") {
               presentingErrors {
                   let folder = DeckFolder(name: newFolderName!)
                   modelContext.insert(folder)
                   try modelContext.save()
                   newFolderName = nil
               }
           }
           .disabled((newFolderName?.isEmpty ?? true))
            
           Button("Cancel", role: .cancel) { }
       }
        .alert(deleteConfirmationTitle(for: stagedForDeletion), isPresented: $stagedForDeletion.notNil()) {
            Button("Delete", role: .destructive) {
                guard let stagedForDeletion else { fatalError() }
                deleteDecks(offsets: stagedForDeletion)
            }
        }
    }
    
    func deleteConfirmationTitle(for indexSet: IndexSet?) -> String {
        if let firstIndex = stagedForDeletion?.first, stagedForDeletion?.count == 1 {
            let item = items[firstIndex]
            return "Delete \(item.typeSingular) '\(item.name)'?"
        }
        return "Delete \(indexSet?.count ?? 0) items?"
    }
        
    private func confirmDeleteDecks(offsets: IndexSet) {
        stagedForDeletion = offsets
    }
    
    private func deleteDecks(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                switch items[index] {
                case .deck(let deck):
                    modelContext.delete(deck)
                    presentingErrors {
                        let mediaURL = deck.mediaLibURL
                        try FileManager.default.removeItem(at: mediaURL)
                        try modelContext.save()
                    }
                case .folder(let folder):
                    modelContext.delete(folder)
                    presentingErrors {
                        try modelContext.save()
                    }
                }
            }
        }
    }
}


enum HomeItem: Identifiable {
    var id: ObjectIdentifier {
        switch self {
        case .deck(let deck):
            deck.id
        case .folder(let folder):
            folder.id
        }
    }
    
    case folder(DeckFolder)
    case deck(LocalDeck)
    
    var searchTargets: [String] {
        switch self {
        case .deck(let deck):
            return [deck.name]
        case .folder(let folder):
            return [folder.name]
        }
    }

    var createdAt: Date {
        switch self {
        case .deck(let deck):
            deck.createdAt
        case .folder(let folder):
            folder.createdAt
        }
    }
    
    var typeSingular: String {
        switch self {
        case .deck: return "deck"
        case .folder: return "folder"
        }
    }
    
    var name: String {
        switch self {
        case .deck(let deck): deck.name
        case .folder(let folder): folder.name

        }
    }
}
