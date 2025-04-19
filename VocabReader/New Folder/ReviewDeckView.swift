//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//



import Foundation
import SwiftUI

struct ReviewDeckView: View {
    @State var model: ReviewDeckViewModel
    
    init(deck: Deck, reviewConfigs: ReviewConfigs) {
        self._model = .init(initialValue: ReviewDeckViewModel(deck: deck, reviewConfigs: reviewConfigs))
    }
    
    var body: some View {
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
            
//            HStack {
//                if model.currentState == .hint {
//                    Button(action: {
//                        model.
//                    }, label: <#T##() -> View#>)
//                }
//            }
        }
        .task() {
            await model.start()
        }
    }
}


extension Card {
    var hint: String? {
        back
    }
    
    var answer: String? {
        front
    }
}
