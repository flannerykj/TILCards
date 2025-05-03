//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftUI


struct TextFormField: View {
    let label:String
    @Binding var text: String
    
    var body: some View {
        HStack {
                    Text(label)
                        .foregroundColor(.secondary)
                    TextField("", text: $text)
                        .textFieldStyle(.plain)
                        .multilineTextAlignment(.trailing)
                }
                .padding(.vertical, 8)
    }
}
