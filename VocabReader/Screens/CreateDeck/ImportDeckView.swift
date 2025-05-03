

import Foundation
import SwiftUI
import CSV
import SwiftData

struct ImportDeckView: View {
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
    
    init(isPresented: Binding<Bool>) {
        _isPresented = isPresented
        let newTemplate = CSVColumnToCardFieldsTemplate(templateName: "New Template",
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
        VStack {
            Form {
                TextField("Deck name", text: $deckName)
                
                Button(action: pickFiles, label: {
                    Text("Pick files")
                })
                
                if let selectedURL {
                    Text(selectedURL.relativePath)
                }
                
                
                CSVTemplateSelectionView(selectedTemplate: $selectedTemplate,
                                         allTemplates: templates,
                                         saveTemplate: $saveNewTemplate,
                                         newTemplate: $newTemplate)
                
            }
            Button(action: save, label: {
                Text("Save")
            })
            .disabled(selectedURL == nil)
        }
        .sheet(isPresented: $showDocumentPicker, content: {
            DocumentPicker(didPickDocumentsAt: didPickDocumentsAt)
                .ignoresSafeArea(
                    .container,
                    edges: .all
                )
        })
    }
    
    
    func pickFiles() {
        showDocumentPicker = true
    }

    func didPickDocumentsAt(_ urls: [URL]) {
        selectedURL = urls.first
    }
    
    func save() {
        do {
            try createTemplateIfNeeded()
        } catch {
            globalAlertManager.error("Unable to create new template \(selectedTemplate.templateName ?? "(Untitled)"): \(error.localizedDescription)")
            
        }
        createDeck()
        isPresented = false
    }
    func createTemplateIfNeeded() throws {
        if saveNewTemplate {
            modelContext.insert(selectedTemplate)
            try modelContext.save()
        }
    }
    
    func createDeck() {
        guard let selectedURL else {
            globalAlertManager.error("Select a CSV file to import from")
            return
        }
        
        guard !deckName.isEmpty else {
            globalAlertManager.error("Provide a name for the deck")
            return
        }
        
        let deck = LocalDeck(name: deckName)
        var cards: [Flashcard] = []
        do {

            var mediaFileNames: [String] = []
            
            let rows = try CSVReader(string: try String(contentsOf: selectedURL, encoding: .utf8), delimiter: "\t")
            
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
            

            deck.cards = cards
            
            modelContext.insert(deck)
            try modelContext.save()
            try FileManager.default.createDirectory(at: deck.mediaLibURL,
                                                    withIntermediateDirectories: true)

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
            
            print("Saved!")
            
            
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
