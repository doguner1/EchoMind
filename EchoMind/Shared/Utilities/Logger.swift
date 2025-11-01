//
//  Logger.swift
//  EchoMind
//
//  Created on 2025
//

import Foundation
import OSLog

struct AppLogger {
    
    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.echomind"
    
    // MARK: - Categories
    static let auth = OSLog(subsystem: subsystem, category: "Authentication")
    static let chat = OSLog(subsystem: subsystem, category: "Chat")
    static let database = OSLog(subsystem: subsystem, category: "Database")
    static let ai = OSLog(subsystem: subsystem, category: "AI")
    static let audio = OSLog(subsystem: subsystem, category: "Audio")
    static let cache = OSLog(subsystem: subsystem, category: "Cache")
    static let notification = OSLog(subsystem: subsystem, category: "Notification")
    static let general = OSLog(subsystem: subsystem, category: "General")
    
    // MARK: - Helper Methods
    static func log(_ message: String, category: OSLog = AppLogger.general, type: OSLogType = .default) {
        #if DEBUG
        os_log("%{public}@", log: category, type: type, message)
        #endif
    }
    
    static func error(_ message: String, category: OSLog = AppLogger.general) {
        os_log("%{public}@", log: category, type: .error, message)
    }
    
    static func debug(_ message: String, category: OSLog = AppLogger.general) {
        #if DEBUG
        os_log("%{public}@", log: category, type: .debug, message)
        #endif
    }
}
