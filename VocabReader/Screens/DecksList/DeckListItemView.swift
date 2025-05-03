//
//  Copyright © Uber Technologies, Inc. All rights reserved.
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
