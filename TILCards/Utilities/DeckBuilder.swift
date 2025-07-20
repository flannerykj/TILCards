//
////
////  Created by Flannery Jefferson on 2/2/25.
////
//
//
//import Foundation
//import SwiftCSV
//
//
//enum DeckBuilder {
//    static func buildDeck(named deckName: String,
//                    selectedURL: URL?,
//                    deckDataSource: DeckImportSource,
//                          selectedTemplate: CSVToCardTemplate) async throws -> (LocalDeck, [String]) {
//        
//        var deckSyncInfo: DeckSyncInfo?
//            switch deckDataSource {
//            case .localCSV, .empty:
//                deckSyncInfo = nil
//            case .googleSheetsCSV:
//                guard let selectedURL else {
//                    throw ErrorMessage("URL must be selected")
//                }
//                deckSyncInfo = .init(syncURLString: selectedURL.absoluteString, template: selectedTemplate)
//            }
//         
//        let deck = LocalDeck(name: deckName, syncInfo: deckSyncInfo)
//        guard let cardData = try await deckDataSource.getContent(from: selectedURL) else {
//            fatalError()
//        }
//        deck.cards = try selectedTemplate.buildCards(from: cardData)
//        return (deck, mediaFileNames)
//    }
//}
