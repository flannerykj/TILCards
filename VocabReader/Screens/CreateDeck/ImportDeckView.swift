

import Foundation
import SwiftUI
import SwiftData

enum CreateDeckState: Equatable {
    case ready
    case saving
    case error(String)
    case completed
}
struct ImportDeckView: View, ErrorPresenting {
    let deckDataSource: DeckImportSource
    
    @Environment(\.modelContext) private var modelContext
    @Environment(GlobalAlertManager.self) var globalAlertManager
    @Environment(AppSettingsManager.self) var appSettingsManager

    @Binding var isPresented: Bool
    
    @State var showDocumentPicker: Bool = false
    @State var selectedURL: URL?
    @State var selectedMediaLibURL: URL?
    @State var deckName: String = "New deck"
    @State var selectedTemplate: CSVToCardTemplate = .TIL
    @Environment(\.dismiss) var dismiss
    @State var state: CreateDeckState = .ready
    
    init(deckDataSource: DeckImportSource, isPresented: Binding<Bool>) {
        self.deckDataSource = deckDataSource
        _isPresented = isPresented
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                Form {
                    TextFormField(label: "Deck name", text: $deckName)
                    
                    switch deckDataSource {
                    case .localCSV:
                        Button(action: pickFiles, label: {
                            Text("Pick files")
                        })
                    case .googleSheetsCSV:
                        TextFormField(label: "URL", text: .init(get: { selectedURL?.absoluteString ?? ""},
                                                                set: { selectedURL = URL(string: $0) }))
                    case .empty:
                        EmptyView()
                    }
                    
                    if let selectedURL {
                        Text(selectedURL.relativePath)
                    }
                    
                    if deckDataSource != .empty {
                        Picker("Template", selection: $selectedTemplate) {
                            ForEach(CSVToCardTemplate.allCases) { template in
                                Text(template.rawValue).tag(template)
                            }
                        }
                        .pickerStyle(.inline)
                        
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .destructive) {
                        isPresented = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(action: save, label: {
                        Text("Save")
                    })
                    .disabled((deckDataSource != .empty && selectedURL == nil) || state != .ready)
                }
            }
        }
        .navigationTitle(deckDataSource.title)
        .interactiveDismissDisabled()
        .fileImporter(
            isPresented: $showDocumentPicker,
            allowedContentTypes: [.folder],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                guard let url = urls.first else { return }
                if url.startAccessingSecurityScopedResource() {
                    selectedURL = url
                    // Optionally persist URL here
                } else {
                    print("Could not access folder")
                }
            case .failure(let error):
                print("Import failed: \(error.localizedDescription)")
            }
        }
    }
    
    
    func pickFiles() {
        showDocumentPicker = true
    }
    
    func save() {
        guard state == .ready else {
            globalAlertManager.error("Already saving")
            return
        }
        state = .saving
        Task {
            do {
                try await createDeck()
                state = .completed
                isPresented = false
            } catch {
                state = .ready
                globalAlertManager.error(error.localizedDescription)
            }
        }
    }
    
    func createDeck() async throws {
        guard !deckName.isEmpty else {
            globalAlertManager.error("Provide a name for the deck")
            return
        }
        let syncInfo = try deckDataSource.makeDeckSyncInfo(for: selectedURL,
                                                       template: selectedTemplate)
        let deck = LocalDeck(name: deckName, syncInfo: syncInfo)
      
        do {
            try FileManager.default.createDirectory(at: deck.mediaLibURL,
                                                    withIntermediateDirectories: true)
                
            guard let cardData = try await deckDataSource.getContent(from: selectedURL) else {
                fatalError()
            }
            deck.cards = try await selectedTemplate.buildCards(from: cardData, for: deck)
            let mediaLibURL = deck.mediaLibURL
            modelContext.insert(deck)
            try modelContext.save()
        } catch {
            Logger.error(error.localizedDescription)
            do {
                try FileManager.default.removeItem(at: deck.mediaLibURL)
            } catch {
                throw error
            }
        }
    }
}

func getValidFilesAt(_ url: URL) throws -> [URL] {
    if url.isFileURL  {
        return [url]
    } else {
        let children = try FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: [.isDirectoryKey])
        return try children.flatMap(getValidFilesAt(_:))
    }
}
