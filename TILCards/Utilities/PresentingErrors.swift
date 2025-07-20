
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation


protocol ErrorPresenting {
    var globalAlertManager: GlobalAlertManager { get }
}

extension ErrorPresenting {
    func presentingErrors(_ closure: () throws -> ()) {
        do {
            try closure()
        } catch {
            globalAlertManager.error("\(error.localizedDescription)")
        }
    }
    
    func presentingErrors(_ closure: () async throws -> ()) async {
        do {
            try await closure()
        } catch {
            globalAlertManager.error("\(error.localizedDescription)")
        }
    }
}
