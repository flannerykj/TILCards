//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftUI


struct CardListView: View {
    let cards: [Flashcard]
    @Environment(\.modelContext) var modelContext
    @Environment(NavigationManager.self) var navigationManager
    @Environment(GlobalAlertManager.self) var globalAlertManager

    @State var stagedForDeletion: IndexSet?

    var body: some View {
        List {
            ForEach(cards, id: \.id) { card in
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
                    if let mediaURL = cards[index].backAudioFileURL {
                        try FileManager.default.removeItem(at: mediaURL)
                    }
                    if let mediaURL = cards[index].frontAudioFileURL {
                        try FileManager.default.removeItem(at: mediaURL)
                    }
                    modelContext.delete(cards[index])
                    try modelContext.save()
                } catch {
                    globalAlertManager.error("\(error.localizedDescription)")
                }
            }
        }
    }
}
