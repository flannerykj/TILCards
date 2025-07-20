//
//  LanguageReactorTemplate.swift
//  VocabReader
//
//  Created by Flannery Jefferson on 7/6/25.
//

import Foundation
import SwiftCSV


class LanguageReactorTemplate {
    
    enum Header: Int, CaseIterable {
        case uuid = 0
        case type = 1
        case phrase = 2
        case phrase_translation = 3
        case word = 4
        case word_translation = 8
        case tags
        case source = 16
        case date = 17
        case context = 18
        case context_translation = 19 // or 20
        case image_prev = 21
        case image_next = 22
        case audio = 23
    }
    
    enum PhraseOrWord: String {
        case Phrase
        case Word
    }

    static func buildCards(from contents: String, for deck: LocalDeck) async throws -> [Flashcard] {
        print(contents)
        try FileManager.default.createDirectory(at: deck.mediaLibURL,
                                                withIntermediateDirectories: true)
        
        let csv = try CSV<Enumerated>(string: contents,
                                 delimiter: "\t")
        
        return try await withThrowingTaskGroup(of: Flashcard?.self, returning: [Flashcard].self) { group in
            for cellData in csv.rows {
                group.addTask {
                    let uuid = cellData[Header.uuid.rawValue]
                    let frontText: String
                    let backText: String
                    
                    switch PhraseOrWord(rawValue: cellData[.type]) {
                    case .Phrase:
                        frontText = cellData[.phrase]
                        backText = cellData[.phrase_translation]
                    case .Word:
                        frontText = cellData[.word]
                        backText = cellData[.word_translation]
                    case .none:
                        fatalError()
                    }
                    
                    let frontFace = Cardface(token: frontText,
                                             audioFilename: try saveMedia(named: cellData[.audio], for: deck),
                                             imageFilename: try saveMedia(named: cellData[.image_prev], for: deck))
                    let backFace = Cardface(token: backText)
                    return Flashcard(uuid: uuid, frontFace: frontFace, backFace: backFace, deck: nil, reviews: [], tags: [])
                }
            }
            var cards: [Flashcard] = []
            do {
                while let card = try await group.next() {
                    if let card {
                        cards.append(card)
                    }
                }
            } catch {
                group.cancelAll()
                throw error
            }
            return cards
        }
    }
    
    private static func saveMedia(named filename: String, for deck: LocalDeck) throws -> String {
        guard let cardContentURLString = deck.syncInfo?.syncURLString,
              let cardContentURL = URL(string: cardContentURLString) else {
            throw ErrorMessage("No url in sync info")
        }
        let destinationURL = cardContentURL
            .deletingLastPathComponent()
            .appendingPathComponent("media")
            .appendingPathComponent(filename)
        
        guard FileManager.default.fileExists(atPath: destinationURL.relativePath) else {
            throw ErrorMessage("couldn't find referenced media \(filename)")
        }
        let destination = deck.mediaLibURL.appendingPathComponent(filename)
        try FileManager.default.copyItem(at: destinationURL, to: destination)
        return destinationURL.lastPathComponent
    }
}

fileprivate extension Array {
    subscript(_ column: LanguageReactorTemplate.Header) -> Element {
        self[column.rawValue]
    }
}
