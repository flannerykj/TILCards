
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation
import SwiftUI
import SwiftData

struct RootView: View {
    
    @State private var navigationManager: NavigationManager
    @State private var globalAlertManager: GlobalAlertManager
    @State private var appSettingsManager: AppSettingsManager
    @Environment(\.modelContext) private var modelContext

    @State
    var selectedTab: TabOption = .deckList
    
    init(modelContext: ModelContext) {
        navigationManager = NavigationManager()
        globalAlertManager = GlobalAlertManager()
        appSettingsManager = try! AppSettingsManager(modelContext: modelContext)
    }
    
    var body: some View {
        Group {
            //        TabView(selection: $selectedTab) {
            NavigationStack(path: $navigationManager._path) {
                DeckListView()
                    .navigationDestination(for: NavigationDestination.self) { destination in
                        switch destination {
                        case .deckDetail(let deck):
                            DeckDetailView(deck: deck)
                        case .reviewCards(let cards, let reviewConfigs):
                            let _ = Logger.debug()
                            ReviewDeckView(cards: cards,
                                                                      reviewConfigs: reviewConfigs,
                                                                      modelContext: modelContext)
                        case .deckDetailCards(let deck):
                            CardListView(deck: deck)
                        case .editableCardDetail(let card, let deck):
                            CardDetailView(deck: deck, card: card)
                        }
                    }
            }
        }
        .modifier(AlertHandling())
        .environment(navigationManager)
        .environment(globalAlertManager)
        .environment(appSettingsManager)
    }
}


enum TabOption {
    case deckList
    case revise
    case search
    case account
    
    var iconName: String {
        switch self {
        case .deckList:
            return "house.fill"
        case .revise:
            return "play.fill"
        case .search:
            return "magnifyingglass"
        case .account:
            return "person"
        }
    }
    
    var label: String {
        switch self {
        case .deckList:
            return "Decks"
        case .revise:
            return "Omnirevise"
        case .search:
            return "Search"
        case .account:
            return "Account"
        }
    }
}
