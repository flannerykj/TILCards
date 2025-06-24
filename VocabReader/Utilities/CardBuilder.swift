//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import CSV


enum CardBuilder {
    static func buildCards(for deck: LocalDeck,
                    selectedURL: URL?,
                    deckDataSource: DeckImportSource,
                    selectedTemplate: CSVToCardTemplate) async throws -> ([Flashcard], [String]) {
        var cards: [Flashcard] = []
        var mediaFileNames = [String]()
        if let cardData = try await deckDataSource.createCSV(from: selectedURL) {
            let rows = try CSVReader(string: cardData,
                                     delimiter: selectedTemplate.csvDelimiter)
            
            let colMappings = selectedTemplate.columnMappings
            var rowIndex: Int = 0
            while let rowCells = rows.next() {
                defer { rowIndex += 1 }
                if rowIndex < selectedTemplate.numberHeaderRows { continue }
                var uuid: String?
                var frontAudioFilename: String?
                let frontToken = rowCells[colMappings.frontFaceText]
                
                var backAudioFilename: String?
                let backToken = rowCells[colMappings.backFaceText]
                
                if let uuidCol = colMappings.persistentIdentifier {
                    uuid = rowCells[uuidCol]
                }
                if let frontFaceAudioCol = colMappings.frontAudioFilename {
                    frontAudioFilename = rowCells[frontFaceAudioCol]
                }
                if let backFaceAudioCol = colMappings.backAudioFilename {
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
                let card = Flashcard(uuid: uuid, frontFace: frontFace, backFace: backFace, deck: deck, fsrsInfo: .init())
                cards.append(card)
            }
            
        }
        return (cards, mediaFileNames)
    }
}
