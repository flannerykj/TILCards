//
//  DeckImportSource.swift
//  VocabReader
//
//  Created by Flannery Jefferson on 4/22/25.
//

import Foundation

enum DeckImportSource: String, CaseIterable {
    case localCSV
    case googleSheetsCSV
    case empty
    
    func makeDeckSyncInfo(for url: URL?, template: CSVToCardTemplate) throws -> DeckSyncInfo? {
            switch self {
            case .localCSV, .empty:
                return nil
            case .googleSheetsCSV:
                guard let url else {
                    throw ErrorMessage("URL must be selected")
                }
                return .init(syncURLString: url.absoluteString, template: template)
            }
    }
    
    var title: String {
        switch self {
        case .localCSV:
            return "Upload CSV"
        case .googleSheetsCSV:
            return "Sync with Google Sheet"
        case .empty:
            return "New empty deck"
        }
    }
    
    func getContent(from url: URL?) async throws -> String? {
        switch self {
        case .empty:
            return nil
        case .localCSV:
            guard let url else {
                throw ErrorMessage("Please select a file to import")
            }
            return try String(contentsOf: url, encoding: .utf8)
        case .googleSheetsCSV:
            guard let url else {
                throw ErrorMessage("Please select a published Google Sheets URL")
            }
            let request = URLRequest(url: url)
            do {
                let (data, _) = try await URLSession.shared.data(for: request)
                
                guard let content = String(data: data, encoding: .utf8) else {
                    throw ErrorMessage("No content returned from \(url.absoluteString)")
                }
                return content
            } catch {
                throw ErrorMessage("Error fetching from: \(url.absoluteString): \(error.localizedDescription)")
            }
        }
    }
}



