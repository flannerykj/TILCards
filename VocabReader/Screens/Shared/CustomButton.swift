//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftUI


struct CustomButton: View {
    let label: String
    let color: Color
    let onTap: () -> Void
    
    var body: some View {
        
        Button(action: {
            onTap()
        }) {
            Text(label)
                .frame(maxWidth: .infinity)
                .padding()
                .foregroundStyle(color)
                .overlay(
                    RoundedRectangle(cornerSize: .init(width: Self.cornerRadius,
                                                       height: Self.cornerRadius))
                        .stroke(color, lineWidth: 2)
                )
        }
        .cornerRadius(Self.cornerRadius)
        
    }
    
    private static let cornerRadius: CGFloat = 6
}


