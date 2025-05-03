//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation



class Timer: NSObject {
    var remainingSeconds: Int = 0
    
    private var continuation: CheckedContinuation<(), Error>?
    private var activeTask: Task<(), Error>?
    
    func startTimer(seconds: Int) async throws {

        try await withCheckedThrowingContinuation { c in
            continuation = c
            remainingSeconds = seconds
            resume()
        }
    }
    
    func pause() {
        activeTask?.cancel()
    }
    
    func resume() {
        activeTask = Task {
            while remainingSeconds > 0 {
                try await Task.sleep(for: .seconds(remainingSeconds))
                remainingSeconds -= 1
            }
            continuation?.resume(returning: ())
        }
    }
}
