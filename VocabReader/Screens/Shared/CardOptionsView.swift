
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation
import SwiftUI

struct CardOptionsMenu: View {

    @Environment(GlobalAlertManager.self) var alertManager
    @Environment(\.modelContext) private var modelContext

    let card: Flashcard
    

    var body: some View {
        Menu {

            Button(action: {
                do {
                    card.isIgnored = !card.isIgnored
                    try modelContext.save()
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

