
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation
import SwiftData


public struct Cardface: Codable, Hashable, Sendable {
    var token: String?
    var context: [String: String]?
    var language: String?
    var audioFilename: String?
    var imageFilename: String?
    
    init(token: String?,
         context: [String: String]? = nil,
         language: String? = nil,
         audioFilename: String? = nil,
         imageFilename: String? = nil) {
        self.token = token
        self.context = context
        self.language = language
        self.audioFilename = audioFilename
        self.imageFilename = imageFilename
    }
}
