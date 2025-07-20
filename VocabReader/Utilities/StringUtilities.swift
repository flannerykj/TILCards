
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation


extension String {
    var nilIfEmpty: String? {
        isEmpty ? nil : self
    }
}
