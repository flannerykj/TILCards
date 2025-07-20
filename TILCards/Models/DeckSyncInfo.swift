
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation
import SwiftData


@Model
public final class DeckSyncInfo {
    var lastSyncedAt: Date?
    var syncURLString: String = ""
    var templateID: String = ""
    
    init(syncURLString: String, template: CSVToCardTemplate) {
        self.templateID = template.rawValue
        self.syncURLString = syncURLString
    }
    
    func fetchContent() async throws -> String {
        guard let url = URL(string: syncURLString) else { throw ErrorMessage("Missing url")}
        if url.isFileURL {
            return try String(contentsOf: url, encoding: .utf8)
        } else if url.scheme == "http" || url.scheme == "https" {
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
        } else {
            throw ErrorMessage("Invalid: \(url.absoluteString)")
        }
    }
}
