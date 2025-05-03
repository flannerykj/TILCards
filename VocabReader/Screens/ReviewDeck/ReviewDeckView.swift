//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//

enum ReviewOptions {
    
}

import Foundation
import SwiftUI

struct ReviewDeckView: View {
    @State var model: ReviewDeckViewModel
    @Environment(NavigationManager.self) private var navigationManager
    @Environment(\.modelContext) private var modelContext
    @Environment(DeckDataManager.self) private var deckDataManager
    @Environment(GlobalAlertManager.self) private var globalAlertManager

    init(deck: LocalDeck, reviewConfigs: DeckReviewConfiguration, deckDataManager: DeckDataManager) {
        self._model = .init(initialValue: ReviewDeckViewModel(deck: deck, reviewConfigs: reviewConfigs, deckDataManager: deckDataManager))
    }
    
    var body: some View {
        Group {
            switch model.currentState {
            case .initial:
                Text("Not started")
            case .inProgress(let state):
        
                    VStack {
                        GeometryReader { geo in
                            VStack(alignment: .leading) {
                                Text(model.hint ?? "")
                                    .frame(height: geo.size.height/2)
                                
                                Divider()
                                
                                Text(model.answerText ?? "")
                                    .frame(height: geo.size.height/2)
                            }
                            .padding()
                        }
                    
            
                        ReviewDeckBottomBar(state: state, model: model)
                            .padding()
                    }
                    .edgesIgnoringSafeArea(.bottom)
                .toolbar {
                    if let card = model.currentCard {
                        ToolbarItem(placement: .topBarTrailing) {
                            CardOptionsMenu(card: card)
                        }
                    }
                }
            case .finished:
                Text("Finished")
            }
        }
        .task() {
            do {
                try await model.start()
            } catch {
                globalAlertManager.error(error.localizedDescription)
            }
        }
        .onDisappear() {
            model.pause()
        }
    }
}
