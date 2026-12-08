import Foundation
import Combine
import ServerDTO

enum AttachmentErrorKeys: String, Sendable {
    case errorStatusCode, errorDescription, errorMessage
}

public protocol AttachmentRepository: Sendable {
    func observeDirtyAttachments() async -> DirtyAttachmentsObserver?
    func dirtyAttachments() async -> [Attachment]
    func pushAttachment(attachment: Attachment) async
    func deleteAttachment(attachment: Attachment) async
}

final class AttachmentRepositoryImpl: AttachmentRepository {
    let localDataSource: AttachmentLocalDataSource
    let remoteDataSource: AttachmentRemoteDataSource
    
    init(
        localDataSource: AttachmentLocalDataSource,
        remoteDataSource: AttachmentRemoteDataSource
    ) {
        self.localDataSource = localDataSource
        self.remoteDataSource = remoteDataSource
    }
    
    func observeDirtyAttachments() async -> DirtyAttachmentsObserver? {
        await localDataSource.observeDirtyAttachments()
    }
    
    func dirtyAttachments() async -> [Attachment] {
        await localDataSource.dirtyAttachments()
    }
    
    func pushAttachment(attachment: Attachment) async {
        if let data = await localDataSource.getDataToSend(attachment: attachment) {
            let result = await remoteDataSource.pushAttachment(
                data: data,
                name: attachment.name ?? "attachment",
                contentType: attachment.contentType ?? "application/octet-stream",
                observationRemoteId: attachment.observationRemoteId,
                attachmentRemoteId: attachment.remoteId,
                eventId: attachment.eventId,
                closure: { progress in
                    
                }
            )
            
            switch result {
            case .success(let dto):
                await self.localDataSource.handleAttachmentUploadResponse(dto: dto)
            case .failure(let error):
                if let remoteId = attachment.remoteId {
                    await self.localDataSource.handleAttachmentUploadFailure(remoteId: remoteId, error: error)
                }
            }
        }
    }
    
    func deleteAttachment(attachment: Attachment) async {
        let result = await remoteDataSource.deleteAttachment(
            observationRemoteId: attachment.observationRemoteId,
            attachmentRemoteId: attachment.remoteId,
            eventId: attachment.eventId
        )

        switch result {
        case .success(_):
            if let attachmentId = attachment.attachmentUri {
                await self.localDataSource.deleteAttachment(attachmentUri: attachmentId)
            }
        case .failure(_):
            break
        }
    }
}
