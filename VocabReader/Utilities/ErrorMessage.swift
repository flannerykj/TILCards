
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation


struct ErrorMessage: Error {
    let message: String
    
    init(_ message: String) {
        self.message = message
    }
}
