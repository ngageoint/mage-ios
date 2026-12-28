//
//  Filter.m
//  MAGE
//
//  Created by William Newman on 1/13/17.
//

import Foundation

@objcMembers
public class MageFilter: NSObject {
    
    public static func getFilterString() -> String {
        let filters = NSMutableArray()
        
        let timeFilterString = TimeFilter.getObservationTimeFilterString()
        
        if timeFilterString.count > 0, timeFilterString != "All" {
            filters.add(timeFilterString)
        }
        
        let observationFilters = NSMutableArray()
        
        if Observations.getFavoritesFilter() {
            observationFilters.add("Favorites")
        }
        
        if Observations.getImportantFilter() {
            observationFilters.add("Important")
        }
        
        let observationFilterString = observationFilters.componentsJoined(by: " & ")
        
        if observationFilterString.count > 0 {
            filters.add(observationFilterString)
        }
        
        return filters.componentsJoined(by: ", ")
    }
    
    public static func getLocationFilterString() -> String {
        let filters = NSMutableArray()
        
        let timeFilterString = TimeFilter.getLocationTimeFilterString()
        
        if timeFilterString.count > 0, timeFilterString != "All" {
            filters.add(timeFilterString)
        }
        
        return filters.componentsJoined(by: ", ")
    }
}
