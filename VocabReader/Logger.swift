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
        print(">> \(timestamp) \(level.rawValue): \(prefix)\(message)")
    }

    func debug(_ message: String = "", file: String = #file, function: String = #function, truncate: Bool = false, shouldLog: Bool = true) {
        if shouldLog {
            let file = file.split(separator: "/").last!.replacingOccurrences(of: ".swift", with: "")
            let function = function.split(separator: "(").first!
            let date = Date()
            let calendar = Calendar.current
            let hour = calendar.component(.hour, from: date)
            let minutes = calendar.component(.minute, from: date)
            let seconds = calendar.component(.second, from: date)
            var log = ">> \(hour):\(minutes):\(seconds) -- \(file) - \(function): \(message)"
            if truncate {
                log = log.trunc(length: 100)
            }
            print(log)
        }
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
fileprivate extension String {
    func trunc(length: Int, trailing: String = "…") -> String {
      return (self.count > length) ? self.prefix(length) + trailing : self
    }
}

