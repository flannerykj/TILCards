

import Foundation
import SwiftUI
import CSV

struct ImportDeckView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.alertsManager) var alertsManager
    
    @Binding var isPresented: Bool
    
    @State
    var showDocumentPicker: Bool = false

    @State
    var selectedURL: URL?
    
    @State
    var deckName: String = "New deck"

    var body: some View {
        Form {
            TextField("Deck name", text: $deckName)
            
            Button(action: pickFiles, label: {
                Text("Pick files")
            })
            
            if let selectedURL {
                Text(selectedURL.relativePath)
            }
            
            Button(action: save, label: {
                Text("Save")
            })
            .disabled(selectedURL == nil)
        }
        .padding()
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
        guard let selectedURL else {
            alertsManager.showError("Select a CSV file to import from")
            return
        }
        
        guard !deckName.isEmpty else {
            alertsManager.showError("Provide a name for the deck")
            return
        }
        
        let deck = Deck(name: deckName)
        var cards: [Card] = []
        do {

            var mediaFileNames: [String] = []
            
            let rows = try CSVReader(string: try String(contentsOf: selectedURL, encoding: .utf8), delimiter: "\t")
            
            while let rowCells = rows.next() {
                let audioFilename = rowCells[LRExportHeaders.token_audio_filename.rawValue]
                if !audioFilename.isEmpty {
                    mediaFileNames.append(audioFilename)
                }
                let card = Card(front: rowCells[LRExportHeaders.source.rawValue],
                                back: rowCells[LRExportHeaders.source_translation.rawValue],
                                back_audio_filename: audioFilename.isEmpty ? nil : audioFilename)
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
                print("Relative: \(url.relativePath). Exists: \(FileManager.default.fileExists(atPath: url.relativePath))")
                print("Absolute: \(url.absoluteString). Exists: \(FileManager.default.fileExists(atPath: url.absoluteString))")

                guard FileManager.default.fileExists(atPath: url.relativePath) else {
                    print("Warning: couldn't find referenced media \(mediaFileName)")
                    continue
                }
                let destination = deck.mediaLibURL.appendingPathComponent(mediaFileName)
                print("destination: \(destination)")
                try FileManager.default.copyItem(at: url, to: destination)
            }
            
            print("Saved!")
            
            isPresented = false
        } catch {
            print("ERROR: ", error)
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

enum LRExportHeaders: Int {
    case phraseOrWord = 1
    case source = 2
    case source_translation = 3
    case token_audio_filename = 23
}

func getValidFilesAt(_ url: URL) throws -> [URL] {
    if url.isFileURL  {
        return [url]
    } else {
        let children = try FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: [.isDirectoryKey])
        return try children.flatMap(getValidFilesAt(_:))
    }
}
