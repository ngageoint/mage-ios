import CoreData
import Persistence

@objcMembers
public class Locations: NSObject {

    public weak var delegate: (any NSFetchedResultsControllerDelegate)? {
        didSet {
            fetchedResultsController.delegate = delegate
        }
    }

    public var fetchedResultsController: NSFetchedResultsController<NSFetchRequestResult>!

    public static func getPredicatesForLocationsForMap() -> NSMutableArray {
        let predicates = getPredicatesForLocations()

        predicates.add(
            NSPredicate(
                value: !UserDefaults.standard.bool(forKey: "hidePeople")
            )
        )

        return predicates
    }

    public static func getPredicatesForLocations() -> NSMutableArray {
        let prefs = UserDefaults.standard

        let predicates = NSMutableArray(
            objects:
                NSPredicate(
                    format: "eventId == %@",
                    Server.currentEventId() ?? -1
                ),
            NSPredicate(
                format: "user.remoteId != %@",
                (prefs.value(forKey: "currentUserId") as? String) ?? ""
            )
        )

        if let timePredicate = TimeFilter.getLocationTimePredicate(forField: "timestamp") {
            predicates.add(timePredicate)
        }

        return predicates
    }

    public static func locationsForAllUsers() -> Locations {
        let fetchedResultsController = Location.mr_fetchAllSorted(
            by: "timestamp",
            ascending: false,
            with: NSCompoundPredicate(
                andPredicateWithSubpredicates: getPredicatesForLocations() as! [NSPredicate]
            ),
            groupBy: nil,
            delegate: nil,
            in: NSManagedObjectContext.mr_default()
        )

        return Locations(fetchedResultsController: fetchedResultsController)
    }

    public static func locationsForMap() -> Locations {
        let fetchedResultsController = Location.mr_fetchAllSorted(
            by: "timestamp",
            ascending: false,
            with: NSCompoundPredicate(
                andPredicateWithSubpredicates: getPredicatesForLocationsForMap() as! [NSPredicate]
            ),
            groupBy: nil,
            delegate: nil,
            in: NSManagedObjectContext.mr_default()
        )

        return Locations(fetchedResultsController: fetchedResultsController)
    }

    public static func locationsForUser(_ user: NSManagedObject) -> Locations {
        let strongUser = user as! User

        let fetchedResultsController = Location.mr_fetchAllSorted(
            by: "timestamp",
            ascending: false,
            with: NSPredicate(
                format: "user = %@ AND eventId == %@",
                strongUser,
                Server.currentEventId() ?? -1
            ),
            groupBy: nil,
            delegate: nil,
            in: NSManagedObjectContext.mr_default()
        )

        return Locations(fetchedResultsController: fetchedResultsController)
    }

    public init(fetchedResultsController: NSFetchedResultsController<NSFetchRequestResult>) {
        self.fetchedResultsController = fetchedResultsController
        super.init()
    }
}
