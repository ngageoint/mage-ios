//
//  MockObservationPushDelegate.swift
//  MAGETests
//
//  Created by Daniel Barela on 11/17/21.
//  Copyright © 2021 National Geospatial Intelligence Agency. All rights reserved.
//

import Foundation
import Persistence
@testable import MAGE

class MockObservationPushDelegate: NSObject, ObservationPushDelegate {
    var didPushCalled = false;
    var pushedObservation: ObservationCD?;
    var success = false;
    var error: Error?
    
    func didPush(observation: ObservationCD, success: Bool, error: Error?) {
        didPushCalled = true
        pushedObservation = observation
        self.success = success;
        self.error = error;
    }
}
