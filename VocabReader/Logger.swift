//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation

import Foundation

enum LogLevel: String {
    case debug = "🐞 DEBUG"
    case info = "ℹ️ INFO"
    case warning = "⚠️ WARNING"
    case error = "❌ ERROR"
}

final class Logger {
    static let shared = Logger()
    
    private let dateFormatter: DateFormatter
    
    private init() {
        dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS"
    }

    func log(_ message: String, level: LogLevel = .info, subsystem: String? = nil) {
        let timestamp = dateFormatter.string(from: Date())
        let prefix = subsystem != nil ? "[\(subsystem!)] " : ""
        print("\(timestamp) \(level.rawValue): \(prefix)\(message)")
    }

    func debug(_ message: String, subsystem: String? = nil) {
        log(message, level: .debug, subsystem: subsystem)
    }

    func info(_ message: String, subsystem: String? = nil) {
        log(message, level: .info, subsystem: subsystem)
    }

    func warning(_ message: String, subsystem: String? = nil) {
        log(message, level: .warning, subsystem: subsystem)
    }

    func error(_ message: String, subsystem: String? = nil) {
        log(message, level: .error, subsystem: subsystem)
    }
}
