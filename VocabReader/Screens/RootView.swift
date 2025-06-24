//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftUI
import SwiftData

struct RootView: View {
    
    @State private var navigationManager: NavigationManager
    @State private var deckDataManager: DeckDataManager
    @State private var globalAlertManager: GlobalAlertManager
    @State private var appSettingsManager: AppSettingsManager
    
    init(modelContext: ModelContext) {
        navigationManager = NavigationManager()
        deckDataManager = DeckDataManager(modelContext: modelContext)
        globalAlertManager = GlobalAlertManager()
        appSettingsManager = try! AppSettingsManager(modelContext: modelContext)
    }
    
    var body: some View {
        Group {
            NavigationStack(path: $navigationManager.path) {
                DeckListView()
                    .navigationDestination(for: NavigationDestination.self) { destination in
                        switch destination {
                        case .deckDetail(let deck):
                            DeckDetailView(deck: deck)
                        case .reviewDeck(let deck):
                            ReviewDeckView(deck: deck,
                                           reviewConfigs: deck.reviewConfigs ?? .defaults,
                                           deckDataManager: deckDataManager)
                        case .deckDetailCards(let deck):
                            CardListView(cards: deck.cards)
                        case .editableCardDetail(let card, let deck):
                            CardDetailView(deck: deck, card: card)
                        }
                    }
            }
        }
        .modifier(AlertHandling())
        .environment(navigationManager)
        .environment(deckDataManager)
        .environment(globalAlertManager)
        .environment(appSettingsManager)
    }
}
