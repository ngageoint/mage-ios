import CoreData
import Persistence

@objcMembers
public class Observations: NSObject {

    public var fetchedResultsController: NSFetchedResultsController<NSFetchRequestResult>!

    public weak var delegate: (any NSFetchedResultsControllerDelegate)? {
        didSet {
            fetchedResultsController.delegate = delegate
        }
    }

    public static func getImportantFilter() -> Bool {
        let defaults = UserDefaults.standard
        return defaults.importantFilterKey
    }

    public static func setImportantFilter(_ filter: Bool) {
        let defaults = UserDefaults.standard
        defaults.importantFilterKey = filter
        defaults.synchronize()
    }

    public static func getFavoritesFilter() -> Bool {
        let defaults = UserDefaults.standard
        return defaults.favoritesFilterKey
    }

    public static func setFavoritesFilter(_ filter: Bool) {
        let defaults = UserDefaults.standard
        defaults.favoritesFilterKey = filter
        defaults.synchronize()
    }

    public static func getPredicatesForObservationsForMap() -> NSMutableArray {
        let predicates = getPredicatesForObservations()
        let defaults = UserDefaults.standard

        predicates.add(NSPredicate(value: !defaults.hideObservations))

        return predicates
    }

    public static func getPredicatesForObservations() -> NSMutableArray {
        let predicates = NSMutableArray(
            object: NSPredicate(
                format: "eventId == %@",
                Server.currentEventId() ?? -1
            )
        )

        if let timePredicate = TimeFilter.getObservationTimePredicate(forField: "timestamp") {
            predicates.add(timePredicate)
        }

        if getImportantFilter() {
            predicates.add(
                NSPredicate(
                    format: "observationImportant.important = %@",
                    NSNumber(value: true)
                )
            )
        }

        if getFavoritesFilter() {
            let currentUser = User.fetchCurrentUser(
                context: NSManagedObjectContext.mr_default()
            )!

            predicates.add(
                NSPredicate(
                    format: "favorites.favorite CONTAINS %@ AND favorites.userId CONTAINS %@",
                    NSNumber(value: true),
                    currentUser.remoteId!
                )
            )
        }

        return predicates
    }

    // Purely for Swift because calling Observations.observations() is impossible
    public static func list() -> Observations {
        return observations()
    }

    public static func observations() -> Observations {
        let predicates = getPredicatesForObservations()

        let fetchRequest = ObservationCD.mr_requestAllSorted(
            by: "timestamp",
            ascending: false,
            with: NSCompoundPredicate(andPredicateWithSubpredicates: predicates as! [NSPredicate])
        )

        let fetchedResultsController = NSFetchedResultsController(
            fetchRequest: fetchRequest,
            managedObjectContext: NSManagedObjectContext.mr_default(),
            sectionNameKeyPath: "dateSection",
            cacheName: nil
        )

        return Observations(fetchedResultsController: fetchedResultsController)
    }

    public static func observationsForMap() -> Observations {
        let predicates = getPredicatesForObservationsForMap()

        let fetchRequest = ObservationCD.mr_requestAllSorted(
            by: "timestamp",
            ascending: true,
            with: NSCompoundPredicate(andPredicateWithSubpredicates: predicates as! [NSPredicate])
        )

        let fetchedResultsController = NSFetchedResultsController(
            fetchRequest: fetchRequest,
            managedObjectContext: NSManagedObjectContext.mr_default(),
            sectionNameKeyPath: "dateSection",
            cacheName: nil
        )

        return Observations(fetchedResultsController: fetchedResultsController)
    }

    public static func hideObservations() -> Observations {
        let fetchRequest = ObservationCD.mr_requestAllSorted(
            by: "timestamp",
            ascending: false,
            with: NSPredicate(value: false)
        )

        let fetchedResultsController = NSFetchedResultsController(
            fetchRequest: fetchRequest,
            managedObjectContext: NSManagedObjectContext.mr_default(),
            sectionNameKeyPath: "dateSection",
            cacheName: nil
        )

        return Observations(fetchedResultsController: fetchedResultsController)
    }

    public static func observationsForUser(_ user: NSManagedObject) -> Observations {
        let strongUser = user as! User

        let fetchRequest = ObservationCD.mr_requestAllSorted(
            by: "dirty,timestamp",
            ascending: false,
            with: NSPredicate(
                format: "user == %@ AND eventId == %@",
                strongUser,
                Server.currentEventId() ?? -1
            )
        )

        let fetchedResultsController = NSFetchedResultsController(
            fetchRequest: fetchRequest,
            managedObjectContext: NSManagedObjectContext.mr_default(),
            sectionNameKeyPath: "dirtySection",
            cacheName: nil
        )

        return Observations(fetchedResultsController: fetchedResultsController)
    }

    public static func observationsForObservation(_ observation: NSManagedObject) -> Observations {
        let strongObservation = observation as! ObservationCD

        let fetchRequest = ObservationCD.mr_requestAllSorted(
            by: "timestamp",
            ascending: false,
            with: NSPredicate(format: "(self = %@)", strongObservation)
        )

        let fetchedResultsController = NSFetchedResultsController(
            fetchRequest: fetchRequest,
            managedObjectContext: NSManagedObjectContext.mr_default(),
            sectionNameKeyPath: nil,
            cacheName: nil
        )

        return Observations(fetchedResultsController: fetchedResultsController)
    }

    public init(fetchedResultsController: NSFetchedResultsController<NSFetchRequestResult>) {
        self.fetchedResultsController = fetchedResultsController
        super.init()
    }
}
