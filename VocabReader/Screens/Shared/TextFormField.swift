
//
//  Created by Flannery Jefferson on 2/2/25.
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
    }
}
