//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftData
//enum LRExportHeaders: Int {
//    case phraseOrWord = 1
//    case source = 2
//    case source_translation = 3
//    case token_audio_filename = 23
//}

enum CardfaceField: String, Codable, CaseIterable {
    case token = "Token"
    case audioFilename = "Audio Filename"

    var keyPath: KeyPath<Cardface, String?> {
        switch self {
        case .token: return \.token
        case .audioFilename: return \.audioFilename
        }
    }
}


enum CSVDelimiter: String {
    case tab = "\t"
    case comma = ","
    
    static let `default` = CSVDelimiter.tab
}


@Model
public final class CSVColumnToCardFieldsTemplate {
    var templateName: String?
    
    // Map a field of `Cardface` model to a column index
    var frontFaceMappings: [String: Int]
    var backFaceMappings: [String: Int]
    var ignoreFirstRows: Int = 0
    var rawDelimiter: String
    var delimiter: CSVDelimiter {
        get { CSVDelimiter(rawValue: rawDelimiter) ?? .default }
        set { rawDelimiter = newValue.rawValue }
    }
    
    enum Face {
            case front
            case back
        }

        subscript(face: Face, field: CardfaceField) -> Int? {
            get {
                switch face {
                case .front:
                    return frontFaceMappings[field.rawValue]
                case .back:
                    return backFaceMappings[field.rawValue]
                }
            }
            set {
                switch face {
                case .front:
                    frontFaceMappings[field.rawValue] = newValue
                case .back:
                    backFaceMappings[field.rawValue] = newValue
                }
            }
        }
    
    init(templateName: String? = nil,
         frontFaceMappings: [String: Int],
         backFaceMappings: [String: Int],
         ignoreFirstRows: Int,
         delimiter: CSVDelimiter) {
        self.templateName = templateName
        self.frontFaceMappings = frontFaceMappings
        self.backFaceMappings = backFaceMappings
        self.ignoreFirstRows = ignoreFirstRows
        self.rawDelimiter = delimiter.rawValue
    }
    
    static let New = CSVColumnToCardFieldsTemplate(templateName: "New",
                                                       frontFaceMappings: [
                                                        CardfaceField.token.rawValue: 0,
                                                       ],
                                                       backFaceMappings: [
                                                        CardfaceField.token.rawValue: 1,
                                                       ],
                                                       ignoreFirstRows: 0,
                                                   delimiter: .tab)
    
    static let LRExportTemplate = CSVColumnToCardFieldsTemplate(templateName: "LRExport",
                                                                frontFaceMappings: [
                                                                    CardfaceField.token.rawValue: 3,
                                                                ],
                                                                backFaceMappings: [
                                                                    CardfaceField.token.rawValue: 2,
                                                                    CardfaceField.audioFilename.rawValue: 23

                                                                ],
                                                                ignoreFirstRows: 1, delimiter: .tab)
}
