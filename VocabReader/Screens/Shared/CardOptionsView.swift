//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftUI

struct CardOptionsMenu: View {

    @Environment(DeckDataManager.self) var deckDataManager: DeckDataManager
    @Environment(GlobalAlertManager.self) var alertManager

    let card: Flashcard
    

    var body: some View {
        Menu {

            Button(action: {
                do {
                    try deckDataManager.toggleCardIgnored(card)
                } catch {
                    alertManager.error(error.localizedDescription)
                }
            }, label: {
                HStack {
                    Image(systemName: card.isIgnored ? "circle.slash.fill" : "circle.slash")
                    Text(card.isIgnored ? "Unignore" : "Ignore")
                }
            })

            
        } label: {
            Image(systemName: "ellipsis")
        }
    }
}

