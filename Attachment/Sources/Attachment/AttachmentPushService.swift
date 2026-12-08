import Alamofire
import AsyncAlgorithms
import Foundation
import APIRouter

@MainActor
protocol AttachmentPushService {
    func start() async
    func stop()
}

@MainActor
@objc class AttachmentPushServiceImpl: NSObject, AttachmentPushService {
    let attachmentRepository: AttachmentRepository
    let dataConnectionUtilities: DataConnectionUtilities
    var dirtyAttachmentsObserver: DirtyAttachmentsObserver?
    
    init(
        attachmentRepository: AttachmentRepository,
        dataConnectionUtilities: DataConnectionUtilities
    ) {
        self.attachmentRepository = attachmentRepository
        self.dataConnectionUtilities = dataConnectionUtilities
    }
    
    @objc var started: Bool = false
        
    var interval: Duration {
        dataConnectionUtilities.getAttachmentPushFrequency()
    }
    var pushingAttachments: [URL : Attachment] = [:]
    
    var pusher: Task<(), Never>?
    var timerTask: Task<(), Never>?
    
    @objc func start() async {
        guard !started else { return }
        self.started = true;
        
        await observeDirtyAttachments()
        self.timerTask = Task {
            await startRepeatingTimer()
        }
    }
    
    func startRepeatingTimer() async {
        let timer = AsyncTimerSequence(interval: interval, clock: ContinuousClock())
        
        for await _ in timer {
            let dirty = await attachmentRepository.dirtyAttachments()
            await pushAttachments(dirty)
        }
    }
    
    deinit {
        pusher?.cancel()
        timerTask?.cancel()
    }
    
    func observeDirtyAttachments() async {
        let dirtyAttachmentsObserver = await attachmentRepository.observeDirtyAttachments()
        let attachments = Observations {
            dirtyAttachmentsObserver?.attachments
        }.compactMap { $0 }

        self.dirtyAttachmentsObserver = dirtyAttachmentsObserver
        pusher = Task { @MainActor [weak self] in
            for await dirtyAttachmentsArray in attachments {
                guard let self, !Task.isCancelled else { return }
                await self.pushAttachments(dirtyAttachmentsArray)
            }
        }
    }
    
    @objc func stop() {
        timerTask?.cancel()
        timerTask = nil
        pusher?.cancel()
        pusher = nil
        dirtyAttachmentsObserver?.stop()
        dirtyAttachmentsObserver = nil
        self.started = false;
    }
    
    func pushAttachments(_ attachments: [Attachment]) async {
        if !dataConnectionUtilities.shouldPushAttachments() { return }
        
        // only push attachments that haven't already been told to be pushed
        var attachmentsToPush: [URL : Attachment] = [:]
        
        for attachment in attachments {
            if let attachmentUri = attachment.attachmentUri,
               self.pushingAttachments[attachmentUri] == nil
            {
                self.pushingAttachments[attachmentUri] = attachment
                attachmentsToPush[attachmentUri] = attachment;
            }
        }
        
        AttachmentPackage.logger.info("Pushing Attachments \(attachmentsToPush)")
        
        for attachment in attachmentsToPush.values {
            Task {
                // determine if this is a delete or a push
                if attachment.markedForDeletion {
                    await attachmentRepository.deleteAttachment(attachment: attachment)
                } else {
                    await attachmentRepository.pushAttachment(attachment: attachment)
                }
                if let uri = attachment.attachmentUri {
                    self.pushingAttachments.removeValue(forKey: uri)
                }
            }
        }
    }
}
