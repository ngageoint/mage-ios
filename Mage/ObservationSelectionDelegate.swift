//
//  ObservationSelectionDelegate.swift
//  MAGE
//
//  Created by Daniel Barela on 8/5/26.
//  Copyright © 2026 National Geospatial Intelligence Agency. All rights reserved.
//


import Foundation
import MapKit
import Persistence

public protocol ObservationSelectionDelegate: AnyObject {
    func selectedObservation(_ observation: ObservationCD)

    func selectedObservation(
        _ observation: ObservationCD,
        region: MKCoordinateRegion
    )

    func observationDetailSelected(_ observation: ObservationCD)

    func getDirections(_ observation: ObservationCD)

    func favorite(_ observation: ObservationCD)
}

public extension ObservationSelectionDelegate {
    func getDirections(_ observation: ObservationCD) { }

    func favorite(_ observation: ObservationCD) { }
}
