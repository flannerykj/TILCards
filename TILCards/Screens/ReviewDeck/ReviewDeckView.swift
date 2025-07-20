
//
//  Created by Flannery Jefferson on 2/2/25.
//

import Foundation
import SwiftUI
import SwiftData

struct ReviewDeckView: View, ErrorPresenting {
    @State private var model: ReviewDeckViewModel
    
    @Environment(NavigationManager.self) private var navigationManager
    @Environment(\.modelContext) private var modelContext
    @Environment(GlobalAlertManager.self) var globalAlertManager
    
    init(cards: [ReviewCard], reviewConfigs: DeckReviewConfiguration, modelContext: ModelContext) {
        _model = .init(initialValue: .init(cardQueue: cards,
                                           reviewConfigs: reviewConfigs,
                                           modelContext: modelContext))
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
                                    .padding([.leading, .trailing])
                                    .frame(height: geo.size.height/2)
                                
                                Divider()
                                
                                Text(model.answerText ?? "")
                                    .padding([.leading, .trailing])
                                    .frame(height: geo.size.height/2)
                            }
                        }
                        ReviewDeckBottomBar(state: state, model: model)
                            .padding([.leading, .trailing])
                    }
//                .toolbar {
//                    if let card = model.currentCard {
//                        ToolbarItem(placement: .topBarTrailing) {
//                            CardOptionsMenu(card: card)
//                        }
//                    }
//                }
            case .finished:
                Text("Finished")
            }
        }
        .task() {
            await presentingErrors {
                try await model.start()
            }
        }
        .onDisappear() {
            model.pause()
        }
    }
}
