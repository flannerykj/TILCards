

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
    @State var selectedTemplate: CSVColumnToCardFieldsTemplate
    @State var saveNewTemplate: Bool = false
    @State var newTemplate: CSVColumnToCardFieldsTemplate
    @Query var templates: [CSVColumnToCardFieldsTemplate]
    @Environment(\.dismiss) var dismiss
    @State var state: CreateDeckState = .ready
    
    init(deckDataSource: DeckImportSource, isPresented: Binding<Bool>) {
        self.deckDataSource = deckDataSource
        _isPresented = isPresented
        let newTemplate = CSVColumnToCardFieldsTemplate(uuidColumnMapping: deckDataSource == .googleSheetsCSV ? 0 : nil,
                                                        templateName: "New Template",
                                                        frontFaceMappings: [
                                                          CardfaceField.token.rawValue: 0,
                                                        ],
                                                        backFaceMappings: [
                                                          CardfaceField.token.rawValue: 1,
                                                        ],
                                                        ignoreFirstRows: 0,
                                                        delimiter: .tab)
        _newTemplate = .init(initialValue: newTemplate)
        selectedTemplate = newTemplate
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
                    
                    
                    CSVTemplateSelectionView(selectedTemplate: $selectedTemplate,
                                             allTemplates: templates,
                                             saveTemplate: $saveNewTemplate,
                                             newTemplate: $newTemplate)
                    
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
                    .disabled(selectedURL == nil || state != .ready)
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
            try createTemplateIfNeeded()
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
    
    func createTemplateIfNeeded() throws {
        if saveNewTemplate {
            modelContext.insert(selectedTemplate)
            try modelContext.save()
        }
    }

    
    func createDeck() async throws {
        guard !deckName.isEmpty else {
            globalAlertManager.error("Provide a name for the deck")
            return
        }
        
        let deck = LocalDeck(name: deckName)
        var cards: [Flashcard] = []
        do {

            var mediaFileNames: [String] = []
            
            if let cardData = try await deckDataSource.createCSV(from: selectedURL) {
                let rows = try CSVReader(string: cardData,
                                         delimiter: UnicodeScalar(selectedTemplate.delimiter.rawValue)!)
                
                while let rowCells = rows.next() {
                    
                    var frontAudioFilename: String?
                    var frontToken: String?
                    
                    var backAudioFilename: String?
                    var backToken: String?
                    
                    if let frontFaceTokenCol = selectedTemplate[.front, .token] {
                        frontToken = rowCells[frontFaceTokenCol]
                    }
                    if let backFaceTokenCol = selectedTemplate[.back, .token] {
                        backToken = rowCells[backFaceTokenCol]
                    }
                    if let frontFaceAudioCol = selectedTemplate[.front, .audioFilename] {
                        frontAudioFilename = rowCells[frontFaceAudioCol]
                    }
                    if let backFaceAudioCol = selectedTemplate[.back, .audioFilename] {
                        backAudioFilename = rowCells[backFaceAudioCol]
                    }
                    
                    if let backAudioFilename, !backAudioFilename.isEmpty {
                        mediaFileNames.append(backAudioFilename)
                    }
                    if let frontAudioFilename, !frontAudioFilename.isEmpty {
                        mediaFileNames.append(frontAudioFilename)
                    }
                    
                    let frontFace = Cardface(token: frontToken, audioFilename: frontAudioFilename)
                    let backFace = Cardface(token: backToken, audioFilename: backAudioFilename)
                    let card = Flashcard(frontFace: frontFace, backFace: backFace, deck: deck, fsrsInfo: .init())
                    cards.append(card)
                }
            }
            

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
            globalAlertManager.error("Unable to create deck: \(error.localizedDescription)")
            try! FileManager.default.removeItem(at: deck.mediaLibURL)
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
