
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation
import SwiftUI


struct DeckListItemView: View {
    let deck: LocalDeck
    
    var subheading: String {
        return "\(deck.cards.count) cards"
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("\(deck.name)")
                .font(.headline)
            
            HStack {
                Text(subheading)
                    .font(.footnote)
            }
        }
    }
}
struct FolderListItemView: View {
    let folder: DeckFolder
    
    var subheading: String {
        return "\((folder.decks ?? []).count) decks"
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("\(folder.name)")
                .font(.headline)
            
            HStack {
                Text(subheading)
                    .font(.footnote)
            }
        }
    }
}
