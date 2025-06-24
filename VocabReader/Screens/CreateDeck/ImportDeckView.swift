

import Foundation
import SwiftUI
import CSV
import SwiftData

enum CreateDeckState: Equatable {
    case ready
    case saving
    case error(String)
    case completed
}
struct ImportDeckView: View {
    let deckDataSource: DeckImportSource
    
    @Environment(\.modelContext) private var modelContext
    @Environment(GlobalAlertManager.self) var globalAlertManager
    @Environment(AppSettingsManager.self) var appSettingsManager

    @Binding var isPresented: Bool
    
    @State var showDocumentPicker: Bool = false
    @State var selectedURL: URL?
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
        .sheet(isPresented: $showDocumentPicker, content: {
            DocumentPicker(didPickDocumentsAt: didPickDocumentsAt)
                .ignoresSafeArea(
                    .container,
                    edges: .all
                )
        })
        .interactiveDismissDisabled()
    }
    
    
    func pickFiles() {
        showDocumentPicker = true
    }

    func didPickDocumentsAt(_ urls: [URL]) {
        selectedURL = urls.first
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
        
        var deckSyncInfo: DeckSyncInfo?
            switch deckDataSource {
            case .localCSV, .empty:
                deckSyncInfo = nil
            case .googleSheetsCSV:
                guard let selectedURL else {
                    throw ErrorMessage("URL must be selected")
                }
                deckSyncInfo = .init(syncURLString: selectedURL.absoluteString, template: selectedTemplate)
            }

        
        let deck = LocalDeck(name: deckName, syncInfo: deckSyncInfo)
        do {
            let (cards, mediaFileNames) = try await CardBuilder.buildCards(for: deck,
                                               selectedURL: selectedURL,
                                               deckDataSource: deckDataSource,
                                                                           selectedTemplate: selectedTemplate)
            
            deck.cards = cards
            
            modelContext.insert(deck)
            try modelContext.save()
            try FileManager.default.createDirectory(at: deck.mediaLibURL,
                                                    withIntermediateDirectories: true)

            
            if let selectedURL, deckDataSource == .localCSV { // TODO - make configureable via template
                for mediaFileName in mediaFileNames {
                    let url = selectedURL
                        .deletingLastPathComponent()
                        .appendingPathComponent("media")
                        .appendingPathComponent(mediaFileName)
                    
                    guard FileManager.default.fileExists(atPath: url.relativePath) else {
                        Logger.shared.error("couldn't find referenced media \(mediaFileName)")
                        continue
                    }
                    let destination = deck.mediaLibURL.appendingPathComponent(mediaFileName)
                    print("destination: \(destination)")
                    try FileManager.default.copyItem(at: url, to: destination)
                }
            }
        } catch {
            Logger.shared.error(error.localizedDescription)
            globalAlertManager.error("Unable to create deck: \(error.localizedDescription)")
            do {
                try FileManager.default.removeItem(at: deck.mediaLibURL)
            } catch {}
        }
    }
    
    struct DocumentPicker: UIViewControllerRepresentable {
        
        init(didPickDocumentsAt: @escaping ([URL]) -> Void) {
            self.delegate = Delegate(didPickDocumentsAt: didPickDocumentsAt)
        }
        // MARK: - UIViewControllerRepresentable
        

        func makeUIViewController(context: Context) -> some UIViewController {
    
            let vc = UIDocumentPickerViewController(forOpeningContentTypes: [.commaSeparatedText, .directory])
   
            vc.delegate = delegate
            return vc
        }
        
        func updateUIViewController(_ uiViewController: UIViewControllerType, context: Context) {
            
        }
        
        
        class Delegate: NSObject, UIDocumentPickerDelegate {
            let didPickDocumentsAt: ([URL]) -> Void
            
            init(didPickDocumentsAt: @escaping ([URL]) -> Void) {
                self.didPickDocumentsAt = didPickDocumentsAt
            }
            
            // MARK: UIDocumentPickerDelegate
            
            func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
                didPickDocumentsAt(urls)
            }
        }
        
        private let delegate: Delegate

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
