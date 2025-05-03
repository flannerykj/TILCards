//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftData


@Model
public final class Cardface {
    var token: String?
    var context: [String: String]?
    var language: String?
    var audioFilename: String?
    
    init(token: String?,
         context: [String: String]? = nil,
         language: String? = nil,
         audioFilename: String? = nil) {
        self.token = token
        self.context = context
        self.language = language
        self.audioFilename = audioFilename
    }
}
