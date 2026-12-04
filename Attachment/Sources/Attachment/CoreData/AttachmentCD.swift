import CoreData
import Persistence
import SendableExtensions
import ServerDTO

public extension AttachmentCD {
    
    @objc override func prepareForDeletion() {
        super.prepareForDeletion()
        // Delete the associated attachment from the filesystem
        if let localPath = self.localPath, FileManager.default.fileExists(atPath: localPath) {
            try? FileManager.default.removeItem(atPath: localPath)
        } else if let name {
            guard let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
                return
            }
            let url = documentsDirectory.appendingPathComponent("attachments").appendingPathComponent(name)
            if FileManager.default.fileExists(atPath: url.path()) {
                try? FileManager.default.removeItem(at: url)
            }
        }
    }
    
    func apply(
        dto: AttachmentDTO,
        order: Int = 0,
        observation: ObservationCD
    ) {
        url = dto.url
        //        formId = attachment.observationFormId
        remoteId = dto.id
        name = dto.name
        if let size = dto.size {
            self.size = NSNumber(value: size)
        }
        fieldName = dto.fieldName
        self.order = NSNumber(value: order)
        dirty = false
        localPath = dto.localPath
        if let dtoLastModified = dto.lastModified {
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withDashSeparatorInDate, .withFullDate, .withFractionalSeconds, .withTime, .withColonSeparatorInTime, .withTimeZone];
            formatter.timeZone = TimeZone(secondsFromGMT: 0)!;
            lastModified = formatter.date(from: dtoLastModified)
        }
        contentType = dto.contentType
        markedForDeletion = false
        observationFormId = dto.observationFormId?.rawValue
        self.eventId = observation.eventId
        self.observationRemoteId = observation.remoteId
    }
}
