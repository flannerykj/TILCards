
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation
import SwiftUI


struct CardListView: View, ErrorPresenting {
    @Bindable var deck: LocalDeck
    @Environment(\.modelContext) var modelContext
    @Environment(NavigationManager.self) var navigationManager
    @Environment(GlobalAlertManager.self) var globalAlertManager

    @State var stagedForDeletion: IndexSet?
    @State var showDetailForCard: Flashcard?
    
    @State var searchQuery: String = ""
    
    var filteredCards: [Flashcard] {
        if searchQuery.isEmpty {
            return deck.cards
        }
        return deck.cards.filter {
            $0.frontText.lowercased().contains(searchQuery.lowercased()) ||
            $0.backText.lowercased().contains(searchQuery.lowercased())
        }
    }
    var body: some View {
        List {
            ForEach(filteredCards, id: \.id) { card in
                Section {
                    VStack(alignment: .leading) {
                        Text(card.frontText)
                        Divider()
                        Text(card.backText)
                    }
                    .onTapGesture {
                        showDetailForCard = card
                    }
                }
            }
            .onDelete(perform: confirmDeleteCards)
        }
        #if os(iOS)
        .listSectionSpacing(16)
        #endif // TODO - format for macos
        .alert("Delete card?", isPresented: $stagedForDeletion.notNil()) {
            Button("Delete", role: .destructive) {
                guard let stagedForDeletion else { fatalError() }
                deleteCards(offsets: stagedForDeletion)
            }
        }
        .sheet(isPresented: $showDetailForCard.notNil()) {
            NavigationStack {
                CardDetailView(deck: deck, card: showDetailForCard!)
            }
        }
    }

    private func confirmDeleteCards(offsets: IndexSet) {
        stagedForDeletion = offsets
    }
    
    private func deleteCards(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                presentingErrors {
                    let card = filteredCards[index]
                    if let mediaURL = card.backAudioFileURL {
                        try FileManager.default.removeItem(at: mediaURL)
                    }
                    if let mediaURL = card.frontAudioFileURL {
                        try FileManager.default.removeItem(at: mediaURL)
                    }
                    deck.cards.removeAll(where: { $0.id == card.id })
                    modelContext.delete(card)
                    try modelContext.save()
                }
            }
        }
    }
}
