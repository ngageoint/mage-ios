
import Foundation

@objc public enum TimeFilterType: UInt, CaseIterable, Identifiable, Sendable {
    public var id: UInt { self.rawValue }

    case all
    case today
    case last24Hours
    case lastWeek
    case lastMonth
    case custom

    public var title: String {
        switch self {
        case .all: return "All"
        case .today: return "Today"
        case .last24Hours: return "Last 24 hours"
        case .lastWeek: return "Last week"
        case .lastMonth: return "Last month"
        case .custom: return "Custom"
        }
    }

    public var subtitle: String {
        switch self {
        case .all: return "Do not filter observations on time"
        case .today: return "Show todays observations only"
        case .last24Hours: return "Show observations from the last 24 hours"
        case .lastWeek: return "Show observations from the last week"
        case .lastMonth: return "Show observations from the last month"
        case .custom: return "Set a custom date range"
        }
    }
}

@objc public enum TimeUnit: UInt, CaseIterable, Identifiable, Sendable {
    public var id: UInt { self.rawValue }

    case hours
    case days
    case months

    public var title: String {
        switch self {
        case .hours: return "Hours"
        case .days: return "Days"
        case .months: return "Months"
        }
    }
}

@objcMembers
public class TimeFilter: NSObject {

    public static func getObservationTimeFilter() -> TimeFilterType {
        let defaults = UserDefaults.standard
        return defaults.observationTimeFilterKey
    }

    public static func setObservationTimeFilter(_ timeFilter: TimeFilterType) {
        let defaults = UserDefaults.standard
        defaults.observationTimeFilterKey = timeFilter
        defaults.synchronize()
    }

    public static func getObservationTimeFilterString() -> String {
        return observationTimeFilterStringForType(getObservationTimeFilter())
    }

    public static func getObservationCustomTimeFilterUnit() -> TimeUnit {
        let defaults = UserDefaults.standard
        return defaults.observationTimeFilterUnitKey
    }

    public static func setObservationCustomTimeFilterUnit(_ timeUnit: TimeUnit) {
        let defaults = UserDefaults.standard
        defaults.observationTimeFilterUnitKey = timeUnit
        defaults.synchronize()
    }

    public static func getObservationCustomTimeFilterNumber() -> Int {
        let defaults = UserDefaults.standard
        return defaults.observationTimeFilterNumberKey
    }

    public static func setObservationCustomTimeFilterNumber(_ timeNumber: Int) {
        let defaults = UserDefaults.standard
        defaults.observationTimeFilterNumberKey = timeNumber
        defaults.synchronize()
    }

    public static func getLocationTimeFilter() -> TimeFilterType {
        let defaults = UserDefaults.standard
        return defaults.locationTimeFilter
    }

    public static func setLocationTimeFilter(_ timeFilter: TimeFilterType) {
        let defaults = UserDefaults.standard
        defaults.locationTimeFilter = timeFilter
        defaults.synchronize()
    }

    public static func getLocationTimeFilterString() -> String {
        return locationTimeFilterStringForType(getLocationTimeFilter())
    }

    public static func getLocationCustomTimeFilterUnit() -> TimeUnit {
        let defaults = UserDefaults.standard
        return defaults.locationTimeFilterUnit
    }

    public static func setLocationCustomTimeFilterUnit(_ timeUnit: TimeUnit) {
        let defaults = UserDefaults.standard
        defaults.locationTimeFilterUnit = timeUnit
        defaults.synchronize()
    }

    public static func getLocationCustomTimeFilterNumber() -> Int {
        let defaults = UserDefaults.standard
        return defaults.locationTimeFilterNumber
    }

    public static func setLocationCustomTimeFilterNumber(_ timeNumber: Int) {
        let defaults = UserDefaults.standard
        defaults.locationTimeFilterNumber = timeNumber
        defaults.synchronize()
    }

    private static func timeUnitStringForType(_ timeUnit: TimeUnit) -> String {
        switch timeUnit {
        case .hours:
            return "Hours"
        case .months:
            return "Months"
        case .days:
            return "Days"
        }
    }

    private static func timeFilterStringForType(_ timeFilterType: TimeFilterType) -> String {
        switch timeFilterType {
        case .all:
            return "All"
        case .today:
            return "Today"
        case .last24Hours:
            return "Last 24 Hours"
        case .lastWeek:
            return "Last Week"
        case .lastMonth:
            return "Last Month"
        case .custom:
            return "Custom"
        }
    }

    private static func locationTimeFilterStringForType(_ timeFilterType: TimeFilterType) -> String {
        switch timeFilterType {
        case .custom:
            return String(
                format: "Last %ld %@",
                getLocationCustomTimeFilterNumber(),
                timeUnitStringForType(getLocationCustomTimeFilterUnit())
            )
        default:
            return timeFilterStringForType(timeFilterType)
        }
    }

    private static func observationTimeFilterStringForType(_ timeFilterType: TimeFilterType) -> String {
        switch timeFilterType {
        case .custom:
            return String(
                format: "Last %ld %@",
                getObservationCustomTimeFilterNumber(),
                timeUnitStringForType(getObservationCustomTimeFilterUnit())
            )
        default:
            return timeFilterStringForType(timeFilterType)
        }
    }

    public static func getLocationTimePredicate(forField field: String) -> NSPredicate? {
        let timeFilter = getLocationTimeFilter()
        let unit = getLocationCustomTimeFilterUnit()

        switch timeFilter {
        case .custom:
            switch unit {
            case .hours:
                let date = Date().addingTimeInterval(
                    TimeInterval(-60 * 60 * getLocationCustomTimeFilterNumber())
                )
                return NSPredicate(format: "%K >= %@", field, date as NSDate)

            case .days:
                let date = Date().addingTimeInterval(
                    TimeInterval(-24 * 60 * 60 * getLocationCustomTimeFilterNumber())
                )
                return NSPredicate(format: "%K >= %@", field, date as NSDate)

            case .months:
                let components = NSDateComponents()
                components.month = -getLocationCustomTimeFilterNumber()

                let calendar = Calendar.current
                let date = calendar.date(
                    byAdding: components as DateComponents,
                    to: calendar.startOfDay(for: Date()),
                    wrappingComponents: false
                )

                return date.map {
                    NSPredicate(format: "%K >= %@", field, $0 as NSDate)
                }
            }

        default:
            return getTimePredicate(forField: field, andTimeFilter: timeFilter)
        }
    }

    public static func getObservationTimePredicate(forField field: String) -> NSPredicate? {
        let timeFilter = getObservationTimeFilter()
        let unit = getObservationCustomTimeFilterUnit()

        switch timeFilter {
        case .custom:
            switch unit {
            case .hours:
                let date = Date().addingTimeInterval(
                    TimeInterval(-60 * 60 * getObservationCustomTimeFilterNumber())
                )
                return NSPredicate(format: "%K >= %@", field, date as NSDate)

            case .days:
                let date = Date().addingTimeInterval(
                    TimeInterval(-24 * 60 * 60 * getObservationCustomTimeFilterNumber())
                )
                return NSPredicate(format: "%K >= %@", field, date as NSDate)

            case .months:
                let components = NSDateComponents()
                components.month = -getObservationCustomTimeFilterNumber()

                let calendar = Calendar.current
                let date = calendar.date(
                    byAdding: components as DateComponents,
                    to: calendar.startOfDay(for: Date()),
                    wrappingComponents: false
                )

                return date.map {
                    NSPredicate(format: "%K >= %@", field, $0 as NSDate)
                }
            }

        default:
            return getTimePredicate(forField: field, andTimeFilter: timeFilter)
        }
    }

    private static func getTimePredicate(
        forField field: String,
        andTimeFilter timeFilter: TimeFilterType
    ) -> NSPredicate? {

        switch timeFilter {
        case .today:
            let calendar = Calendar.current
            let start = calendar.startOfDay(for: Date())

            let components = NSDateComponents()
            components.day = 1
            components.second = -1

            let end = calendar.date(
                byAdding: components as DateComponents,
                to: Date(),
                wrappingComponents: false
            )!

            return NSPredicate(
                format: "%K >= %@ && %K <= %@",
                field,
                start as NSDate,
                field,
                end as NSDate
            )

        case .last24Hours:
            let date = Date().addingTimeInterval(-24 * 60 * 60)

            return NSPredicate(
                format: "%K>= %@",
                field,
                date as NSDate
            )

        case .lastWeek:
            let start = Calendar.current.startOfDay(for: Date())
            let date = start.addingTimeInterval(-7 * 24 * 60 * 60)

            return NSPredicate(
                format: "%K >= %@",
                field,
                date as NSDate
            )

        case .lastMonth:
            let components = NSDateComponents()
            components.month = -1

            let calendar = Calendar.current
            let date = calendar.date(
                byAdding: components as DateComponents,
                to: calendar.startOfDay(for: Date()),
                wrappingComponents: false
            )!

            return NSPredicate(
                format: "%K >= %@",
                field,
                date as NSDate
            )

        case .custom:
            // TODO
            return nil

        default:
            return nil
        }
    }
}
