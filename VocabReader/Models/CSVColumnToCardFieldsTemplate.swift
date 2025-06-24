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


enum CSVToCardTemplate: String, CaseIterable, Identifiable {
    case TIL
    case vocabList
    case languageReactorExport
    
    var id: String {
        self.rawValue
    }
    
    var numberHeaderRows: Int {
        switch self {
        case .TIL: 2 // 1 header row, plus first row beneath which is always empty.
        case .languageReactorExport, .vocabList: 1
        }
    }
    
    var columnMappings: CSVToCardDataMappings {
        switch self {
        case .TIL:
                .init(persistentIdentifier: 0, frontFaceText: 1, backFaceText: 2, frontAudioFilename: nil, backAudioFilename: nil)
        case .vocabList:
                .init(persistentIdentifier: nil, frontFaceText: 1, backFaceText: 2, frontAudioFilename: nil, backAudioFilename: nil)
        case .languageReactorExport:
                .init(persistentIdentifier: nil, frontFaceText: 2, backFaceText: 3, frontAudioFilename: 23, backAudioFilename: nil)
        }
    }
    
    var csvDelimiter: UnicodeScalar {
        switch self {
        case .TIL, .vocabList:
                ","
        case .languageReactorExport:
            "\t"
        }
    }
}

struct CSVToCardDataMappings {
    let persistentIdentifier: Int?
    let frontFaceText: Int
    let backFaceText: Int
    let frontAudioFilename: Int?
    let backAudioFilename: Int?
}
