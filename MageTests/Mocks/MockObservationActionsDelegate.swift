//
//  MockObservationActionsDelegate.swift
//  MAGETests
//
//  Created by Daniel Barela on 12/23/20.
//  Copyright © 2020 National Geospatial Intelligence Agency. All rights reserved.
//

import Foundation
import Persistence

@testable import MAGE

class MockObservationActionsDelegate: ObservationActionsDelegate {
    var showFavoritesCalled = false;
    var favoriteCalled = false;
    var getDirectionsCalled = false;
    var getDirectionsToObservationsCalled = false;
    var makeImportantCalled = false;
    var makeImportantReason: String?;
    var removeImportantCalled = false;
    var locationStringCopied: String?;
    var copyLocationCalled = false;
    
    var observationSent: ObservationCD?;
    
    func showFavorites(_ observation: ObservationCD) {
        showFavoritesCalled = true;
        observationSent = observation;
    }
    
    func favoriteObservation(_ observation: ObservationCD, completion: ((ObservationCD?) -> Void)?) {
        favoriteCalled = true;
        observationSent = observation;
    }
    
    func getDirections(_ observation: ObservationCD, sourceView: UIView?) {
        getDirectionsCalled = true;
        observationSent = observation;
    }
    
    func getDirectionsToObservation(_ observation: ObservationCD, sourceView: UIView? = nil) {
        getDirectionsToObservationsCalled = true;
        observationSent = observation;
    }
    
    func makeImportant(_ observation: ObservationCD, reason: String) {
        makeImportantCalled = true;
        observationSent = observation;
        makeImportantReason = reason;
    }
    
    func removeImportant(_ observation: ObservationCD) {
        removeImportantCalled = true;
        observationSent = observation;
    }
    
    func copyLocation(_ locationString: String) {
        copyLocationCalled = true;
        locationStringCopied = locationString;
    }
}
