//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftUI


struct CardListView: View {
    @Bindable var deck: LocalDeck
    @Environment(\.modelContext) var modelContext
    @Environment(NavigationManager.self) var navigationManager
    @Environment(GlobalAlertManager.self) var globalAlertManager

    @State var stagedForDeletion: IndexSet?

    var body: some View {
        List {
            ForEach(deck.cards, id: \.id) { card in
                Section {
                    VStack(alignment: .leading) {
                        Text(card.frontText)
                        Divider()
                        Text(card.backText)
                    }
                    .onTapGesture {
                        navigationManager.navigate(to: .editableCardDetail(card, card.deck!))
                    }
                }
            }
            .onDelete(perform: confirmDeleteCards)
        }
        .listSectionSpacing(16)
        .alert("Delete card?", isPresented: .init(get: { stagedForDeletion != nil}, set: { if !$0 { stagedForDeletion = nil } })) {
            Button("Delete", role: .destructive) {
                guard let stagedForDeletion else { fatalError() }
                deleteCards(offsets: stagedForDeletion)
            }
        }
    }

    private func confirmDeleteCards(offsets: IndexSet) {
        stagedForDeletion = offsets
    }
    
    private func deleteCards(offsets: IndexSet) {
        
        withAnimation {
            for index in offsets {
                do {
                    let card = deck.cards[index]
                    if let mediaURL = card.backAudioFileURL {
                        try FileManager.default.removeItem(at: mediaURL)
                    }
                    if let mediaURL = card.frontAudioFileURL {
                        try FileManager.default.removeItem(at: mediaURL)
                    }
                    deck.cards.remove(at: index)
                    modelContext.delete(card)
                    try modelContext.save()
                } catch {
                    globalAlertManager.error("\(error.localizedDescription)")
                }
            }
        }
    }
}
