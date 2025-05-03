//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftUI


struct CardListView: View {
    let cards: [Flashcard]
    
    var body: some View {
        List {
            ForEach(cards, id: \.id) { card in
                Section {
                    VStack(alignment: .leading) {
                        Text(card.frontText)
                        Divider()
                        Text(card.backText)
                    }
                }
            }
        }
        .listSectionSpacing(4)
    }
}
