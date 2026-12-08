//
//  DataConnectionUtilitiesTests.swift
//  MAGETests
//
//  Created by Daniel Barela on 12/1/21.
//  Copyright © 2021 National Geospatial Intelligence Agency. All rights reserved.
//

import Foundation
import Quick
import Nimble
import OHHTTPStubs
import APIRouter

@testable import MAGE

@MainActor
class DataConnectionUtilitiesTests: QuickSpec {
    
    override func spec() {
        
        describe("DataConnectionUtilitiesTests") {
            
            beforeEach {
                TestHelpers.clearAndSetUpStack();
            }
            
            afterEach {
                FeedService.shared.stop();
                HTTPStubs.removeAllStubs();
                TestHelpers.clearAndSetUpStack();
            }
            
            it("should get current wifi ssid") {
                // this is untestable on the simulator
                let wifiSsid = DataConnectionUtilities.shared.getCurrentWifiSsid()
                expect(wifiSsid).to(beNil())
            }
            
            it("should get the connection type") {
                // this is all that is testable on the simulator
                let connectionType = DataConnectionUtilities.shared.connectionType()
                expect(connectionType).to(equal(ConnectionType.wiFi))
            }
        }
    }
}
