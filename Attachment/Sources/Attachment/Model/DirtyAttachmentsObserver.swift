
import Foundation
import Observation
import CoreData
import Persistence

@Observable
@MainActor
public final class DirtyAttachmentsObserver: NSObject, Sendable {
    public var attachments: [Attachment] = []
    
    private var task: Task<Void, any Error>?
    
    init(persistence: PersistenceProtocol) {
        super.init()
        do {
            try observeItems(store: persistence)
        } catch {
            AttachmentPackage.logger.error("Error setting up dirty attachments observer \(error)")
        }
    }

    @MainActor
    func observeItems(store: PersistenceProtocol) throws {
        
        task = Task { [weak self] in
            
            let wrapper: FetchedResultsAsyncStream<Attachment> = try await store.makeFetchedStream(
                request: {
                    let request: NSFetchRequest<AttachmentCD> = AttachmentCD.fetchRequest()
                    request.predicate = NSPredicate(
                        format: "%K != nil && %K = true",
                        #keyPath(AttachmentCD.observationRemoteId),
                        #keyPath(AttachmentCD.dirty)
                    )
                    request.sortDescriptors = [NSSortDescriptor(key: AttachmentKey.lastModified.key, ascending: false)]
                    return request
                },
                sectionNameKeyPath: nil,
                bufferingPolicy: .bufferingNewest(1)
            )
            
            defer { withExtendedLifetime(wrapper) {} }
            
            for await items in wrapper.stream {
                guard let self else { return }
                attachments = items
                AttachmentPackage.coreDataLogger.debug("Dirty Attachments count updated: \(items.count)")
            }
        }
    }
    
    public func stop() {
        task?.cancel()
        task = nil
    }
}
