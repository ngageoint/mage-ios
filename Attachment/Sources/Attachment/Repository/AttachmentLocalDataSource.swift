import Foundation
import Persistence
import CoreData
import UIKit
import ServerDTO

protocol AttachmentLocalDataSource: Actor {
    func observeDirtyAttachments() async -> DirtyAttachmentsObserver?
    func dirtyAttachments() async -> [Attachment]
    func getDataToSend(attachment: Attachment) async -> Data?
    func handleAttachmentUploadResponse(dto: AttachmentDTO) async
    func handleAttachmentUploadFailure(remoteId: String, error: Error?) async
    func deleteAttachment(attachmentUri: URL) async
}

actor AttachmentCoreDataDataSource: AttachmentLocalDataSource {
    
    let persistence: PersistenceProtocol
    
    init(persistence: PersistenceProtocol) {
        self.persistence = persistence
    }
    
    func observeDirtyAttachments() async -> DirtyAttachmentsObserver? {
        return await DirtyAttachmentsObserver(persistence: persistence)
    }
    
    func dirtyAttachments() async -> [Attachment] {
        return await persistence.read { viewContext in
            let request: NSFetchRequest<AttachmentCD> = AttachmentCD.fetchRequest()
            request.predicate = NSPredicate(format: "%K != nil && %K = true", #keyPath(AttachmentCD.observationRemoteId), #keyPath(AttachmentCD.dirty))
            request.sortDescriptors = [NSSortDescriptor(key: AttachmentKey.lastModified.key, ascending: false)]
            return viewContext.fetch(request: request)?.map { attachment in
                Attachment(from: attachment)
            } ?? []
        }
    }
    
    func handleAttachmentUploadFailure(remoteId: String, error: Error?) async {
        do {
            try await persistence.write { writeContext in
                guard let attachment = writeContext.fetchFirst(AttachmentCD.self, key: "remoteId", value: remoteId)
                else {
                    AttachmentPackage.logger.debug("ATTACHMENT - error completing attachment upload, could not retrieve attachment for remote id \(remoteId)")
                    return
                }
                
                var localError: [String: AnyHashable] = [:]
                localError[AttachmentErrorKeys.errorDescription.rawValue] = error?.localizedDescription
                
                if let error = error as? NSError {
                    let statusString: String? = {
                        return error.userInfo[AttachmentErrorKeys.errorMessage.rawValue] as? String
                    }()
                    localError[AttachmentErrorKeys.errorMessage.rawValue] = statusString
                    
                    let statusCode: Int? = {
                        return error.userInfo[AttachmentErrorKeys.errorStatusCode.rawValue] as? Int
                    }()
                    localError[AttachmentErrorKeys.errorStatusCode.rawValue] = statusCode
                }
                
                let syncStatus = SyncStatus(context: writeContext)
                syncStatus.timestamp = Date()
                syncStatus.entityType = SyncStatusEntityType.attachment.rawValue
                syncStatus.error = localError
                syncStatus.entityURI = attachment.objectID.uriRepresentation().absoluteString
                syncStatus.success = false
                try writeContext.save()
            }
        } catch {
            AttachmentPackage.logger.error("Failed to record attachment uload failure \(error)")
        }
    }
    
    func handleAttachmentUploadResponse(dto: AttachmentDTO) async {
        guard let attachmentRemoteId = dto.id else {
            return
        }
        do {
            try await persistence.write { writeContext in
                guard let attachment = writeContext.fetchFirst(AttachmentCD.self, key: "remoteId", value: attachmentRemoteId)
                else {
                    AttachmentPackage.logger.debug("ATTACHMENT - error completing attachment upload, could not retrieve attachment for remote id \(attachmentRemoteId)")
                    return
                }
                
                attachment.dirty = false
                attachment.remoteId = dto.id
                attachment.name = dto.name
                attachment.url = dto.url
                attachment.taskIdentifier = nil
                if let dateString = dto.lastModified,
                   let date = try? Date.ISO8601FormatStyle().parse(dateString)
                {
                    attachment.lastModified = date
                }
                
                let syncStatus = SyncStatus(context: writeContext)
                syncStatus.timestamp = Date()
                syncStatus.entityType = SyncStatusEntityType.attachment.rawValue
                syncStatus.error = nil
                syncStatus.entityURI = attachment.objectID.uriRepresentation().absoluteString
                syncStatus.success = true
                
                try writeContext.save()
                
                if let _ = attachment.url {
                    //            if let attachmentUrl = attachment.url {
                    // TODO: do this when image cache provider is in a package
                    // push local file to the image cache
                    //                if (attachment.contentType ?? "").hasPrefix("image"),
                    //                   let localPath = attachment.localPath,
                    //                   FileManager.default.fileExists(atPath: localPath),
                    //                   let fileData = FileManager.default.contents(atPath: localPath),
                    //                   let image = UIImage(data: fileData)
                    //                {
                    //                    ImageCacheProvider.shared.cacheImage(image: image, key: attachmentUrl)
                    //                }
                    
                }
            }
        } catch {
            AttachmentPackage.logger.error("Error writing attachment upload response \(error)")
        }
    }
    
    func deleteAttachment(attachmentUri: URL) async {
        do {
            guard let id = await persistence.objectID(from: attachmentUri) else {
                return
            }
            try await persistence.write { context in
                guard let attachment = context.object(with: id) as? AttachmentCD
                else {
                    return
                }
                context.delete(attachment)
                try context.save()
            }
        } catch {
            AttachmentPackage.logger.error("Error deleting attachment \(error)")
        }
    }

    func dataPath(attachment: Attachment) -> URL? {
        if let localPath = attachment.localPath, FileManager.default
            .fileExists(atPath: localPath) {
            return URL(fileURLWithPath: localPath, isDirectory: false)
        } else if let name = attachment.name {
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
    
    func getDataToSend(attachment: Attachment) async -> Data? {
        
        do {
            
            if let dataPath = dataPath(attachment: attachment)
            {
                let attachmentData = try Data(contentsOf: dataPath)
                return attachmentData
            }
        } catch {
            AttachmentPackage.logger.error("Error loading data for attachment at path \(attachment.localPath ?? "") \(error)")
        }
        AttachmentPackage.logger.debug("Attachment data nil for observation: \(attachment.remoteId ?? "") at path: \(attachment.localPath ?? "")")
        // TODO: handle this better
        do {
            guard let attachmentUri = attachment.attachmentUri, let attachmentId = await persistence.objectID(from: attachmentUri) else {
                return nil
            }
            try await persistence.write { writeContext in
                guard
                      let attachment = writeContext.object(with: attachmentId) as? AttachmentCD else
                {
                    return
                }
                writeContext.delete(attachment)
                try writeContext.save()
            }
        } catch {
            AttachmentPackage.logger.error("Error deleting attachment due to file not existing for attachment at path \(attachment.localPath ?? "") \(error)")
        }
        return nil
    }
}
