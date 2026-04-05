import Foundation
import os.log

enum LogLevel: String {
    case debug = "DEBUG"
    case info = "INFO"
    case warning = "WARN"
    case error = "ERROR"
}

enum LoggerService {
    private static let subsystem = "com.haptimo.app"
    private static let logger = Logger(subsystem: subsystem, category: "general")

    static func log(_ message: String, level: LogLevel = .debug) {
        #if DEBUG
        switch level {
        case .debug:
            logger.debug("\(message)")
        case .info:
            logger.info("\(message)")
        case .warning:
            logger.warning("\(message)")
        case .error:
            logger.error("\(message)")
        }
        #endif
    }
}
