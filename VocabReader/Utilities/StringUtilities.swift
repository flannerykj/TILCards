//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation


extension String {
    var nilIfEmpty: String? {
        isEmpty ? nil : self
    }
}
