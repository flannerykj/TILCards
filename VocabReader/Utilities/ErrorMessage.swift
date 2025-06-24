//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation


struct ErrorMessage: Error {
    let message: String
    
    init(_ message: String) {
        self.message = message
    }
}
