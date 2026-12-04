import CoreData

@MainActor
public final class FetchedResultsAsyncStream<T: CoreDataDomainModelConvertible>: NSObject, @MainActor NSFetchedResultsControllerDelegate {

    private let frc: NSFetchedResultsController<T.Entity>
    private let continuation: AsyncStream<[T]>.Continuation
    private var lastIDs: [NSManagedObjectID] = []

    public let stream: AsyncStream<[T]>

    public init(
        fetchRequest: NSFetchRequest<T.Entity>,
        context: NSManagedObjectContext,
        sectionNameKeyPath: String? = nil,
        cacheName: String? = nil,
        bufferingPolicy: AsyncStream<[T]>.Continuation.BufferingPolicy
    ) throws {

        let (stream, continuation) = AsyncStream.makeStream(
            of: [T].self,
            bufferingPolicy: bufferingPolicy
        )
        self.stream = stream
        self.continuation = continuation
        frc = NSFetchedResultsController(
            fetchRequest: fetchRequest,
            managedObjectContext: context,
            sectionNameKeyPath: sectionNameKeyPath,
            cacheName: cacheName
        )

        super.init()

        frc.delegate = self

        try frc.performFetch()
        continuation.yield((frc.fetchedObjects ?? []).map { T(from:$0)})
    }
    
    deinit {
        continuation.finish()
    }

    public func controllerDidChangeContent(
        _ controller: NSFetchedResultsController<NSFetchRequestResult>
    ) {
        let objects = frc.fetchedObjects ?? []
        continuation.yield(objects.map { T(from:$0) })
    }
}
