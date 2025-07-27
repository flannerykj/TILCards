
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation
import SwiftUI


struct DeckConfigurationsView: View {
    let deck: LocalDeck
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        
            Picker("Revision Algorithm", selection: .init(get: {
                deck.reviewConfigs?.revisionAlgorithm ?? .default
            }, set: {
                deck.reviewConfigs?.revisionAlgorithm = $0
                try! modelContext.save()
            })) {
                ForEach(ReviewAlogorithm.allCases, id: \.self) { choice in
                    Text(choice.label).tag(Optional(choice))
                }
            }
            .pickerStyle(.menu)
            
            Picker("Card Orientation", selection: .init(get: {
                deck.reviewConfigs?.cardOrientation ?? .default
            }, set: {
                deck.reviewConfigs?.cardOrientation = $0
                try! modelContext.save()
            })) {
                ForEach(CardOrientation.allCases, id: \.self) { choice in
                    Text(choice.label).tag(Optional(choice))
                }
            }
            .pickerStyle(.menu)
            
            HStack {
                Text("Cards per session")
                Spacer()
                TextField("0",
                          value: .init(get: {
                    deck.reviewConfigs?.numberOfCards ?? DeckReviewConfiguration.defaults.numberOfCards
                }, set: {
                    deck.reviewConfigs?.numberOfCards = $0
                    try! modelContext.save()
                }), formatter: NumberFormatter.integer)
                #if os(iOS)
                .keyboardType(.numberPad)
                #endif
                .multilineTextAlignment(.trailing)
                .frame(width: 60)
            }
            
            
            Picker("Play Mode", selection: .init(get: {
                deck.reviewConfigs?.playMode ?? PlayMode.default
            }, set: {
                deck.reviewConfigs?.playMode = $0
                try! modelContext.save()
            })) {
                ForEach(PlayMode.allCases, id: \.self) { choice in
                    Text(choice.label).tag(Optional(choice.rawValue))
                }
            }
            .pickerStyle(.menu)
        
        HStack {
            Toggle("Speak", isOn: .init(get: {
                deck.reviewConfigs?.speak ?? false
            }, set: {
                deck.reviewConfigs?.speak = $0
            }))
        }
    }
}

