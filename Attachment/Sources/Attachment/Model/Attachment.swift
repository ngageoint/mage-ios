
import Foundation
import Persistence
import ServerDTO

public struct Attachment: Sendable, Identifiable, Codable {
    private let localId = UUID()
    public var id: String {
        attachmentUri?.absoluteString ?? localPath ?? localId.uuidString
    }
    
    public var attachmentUri: URL?
    public var unsent: Bool = false
    public var formId: EventFormID?
    public var remoteId: String?
    public var url: String?
    public var name: String?
    public var size: Int?
    public var fieldName: String?
    public var order: Int = 0
    public var dirty: Bool = false
    public var localPath: String?
    public var lastModified: Date?
    public var contentType: String?
    public var observationFormId: ObservationFormID?
    public var eventId: EventID?
    public var observationRemoteId: ObservationID?
    public var markedForDeletion: Bool = false
    
    public var displayURL: URL? {
        
        if let url {
            return URL(string: url)
        } else if let localPath, FileManager.default.fileExists(atPath: localPath) {
            return URL(fileURLWithPath: localPath, isDirectory: false)
        } else if let name {
            guard let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
                return nil
            }
            let url = documentsDirectory.appendingPathComponent("attachments").appendingPathComponent(name)
            if FileManager.default.fileExists(atPath: url.path()) {
                return url
            }
        }
        return nil
    }
    
        enum CodingKeys: String, CodingKey {
            case attachmentUri
            case unsent
            case formId
            case remoteId
            case url
            case name
            case size
            case fieldName
            case order
            case dirty
            case localPath
            case lastModified
            case contentType
            case observationFormId
            case eventId
            case observationRemoteId
            case markedForDeletion
        }
}

extension Attachment: CoreDataDomainModelConvertible {
    
    public init(from attachment: AttachmentCD) {
        attachmentUri = attachment.objectID.uriRepresentation()
        url = attachment.url
//        formId = attachment.observationFormId
        remoteId = attachment.remoteId
        name = attachment.name
        size = attachment.size?.intValue
        fieldName = attachment.fieldName
        order = attachment.order?.intValue ?? 0
        dirty = attachment.dirty
        localPath = attachment.localPath
        lastModified = attachment.lastModified
        contentType = attachment.contentType
        markedForDeletion = attachment.markedForDeletion
        observationFormId = attachment.observationFormId.map(ObservationFormID.init)
        eventId = attachment.eventId.map(EventID.init)
        observationRemoteId = attachment.observationRemoteId.map(ObservationID.init)
    }
    
}

extension Attachment {
    public init(
        attachmentUri: URL? = nil,
        unsent: Bool = false,
        formId: EventFormID? = nil,
        remoteId: String? = nil,
        url: String? = nil,
        name: String? = nil,
        size: NSNumber? = nil,
        fieldName: String? = nil,
        order: NSNumber = 0,
        dirty: Bool = false,
        localPath: String? = nil,
        lastModified: Date? = nil,
        contentType: String? = nil,
        observationFormId: ObservationFormID? = nil,
        eventId: EventID? = nil,
        observationRemoteId: ObservationID? = nil,
        markedForDeletion: Bool = false
    ) {
        self.attachmentUri = attachmentUri
        self.unsent = unsent
        self.formId = formId
        self.remoteId = remoteId
        self.url = url
        self.name = name
        self.size = size?.intValue
        self.fieldName = fieldName
        self.order = order.intValue
        self.dirty = dirty
        self.localPath = localPath
        self.lastModified = lastModified
        self.contentType = contentType
        self.observationFormId = observationFormId
        self.eventId = eventId
        self.observationRemoteId = observationRemoteId
        self.markedForDeletion = markedForDeletion
    }
}
