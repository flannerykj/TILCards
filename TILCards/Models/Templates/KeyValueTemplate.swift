
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation
import SwiftCSV

fileprivate extension Dictionary where Key == String {
    subscript(for key: KeyValueTemplate.Header) -> Value? {
        self[key.rawValue]
    }
}

class KeyValueTemplate {
    enum Header: String {
        case uuid
        case created_at
        case key
        case value
        case tags
        case ignore
        case source_name
        case source_link
        case image
    }
    
    
    static func buildCards(from contents: String, for deck: LocalDeck) throws -> [Flashcard] {
        let csv = try CSV<Named>(string: contents,
                                 delimiter: ",")
        return csv.rows.compactMap { cellData in
            if let ignoreString = cellData[Header.ignore.rawValue], Int(ignoreString) == 1 {
                return nil
            }
            guard let uuid = cellData[Header.uuid.rawValue], !uuid.isEmpty else { return nil }
            
            let tags = cellData[Header.tags.rawValue]?.split(separator: ",").map { String($0)}
            guard let key = cellData[Header.key.rawValue], !key.isEmpty else {
                return nil
            }
            guard let value = cellData[Header.value.rawValue], !value.isEmpty else {
                return nil
            }
            
            let frontFace = Cardface(token: key)
            let backFace = Cardface(token: value)
            return Flashcard(uuid: uuid, frontFace: frontFace, backFace: backFace, deck: nil, reviews: [], tags: (tags ?? []).map { .init(name: $0 )})
        }
        
    }
}
