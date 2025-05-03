//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftUI



struct NavigationLinkButton: View {
    let label: String
    let onTap: () -> Void
    
    var body: some View {
        Button(action: {
               onTap()
            }) {
                HStack {
                    Text(label)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundColor(.gray)
                        .font(.system(size: 13, weight: .semibold))
                }
                .contentShape(Rectangle()) // ensures the whole row is tappable
            }
            .buttonStyle(.plain) // removes default blue tint styling
    }
}
