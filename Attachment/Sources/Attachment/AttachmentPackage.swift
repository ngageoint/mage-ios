import Foundation
import os

enum AttachmentPackage {
    static let logger = Logger(subsystem: "Attachment", category: "Attachment")
    static let coreDataLogger = Logger(subsystem: "Attachment", category: "CoreData")
}
