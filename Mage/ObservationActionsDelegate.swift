//
//  ObservationActionsDelegate.swift
//  MAGE
//
//  Created by Daniel Barela on 1/5/21.
//  Copyright © 2021 National Geospatial Intelligence Agency. All rights reserved.
//

import Foundation
import Persistence

@objc protocol ObservationActionsDelegate {
    @objc optional func viewObservation(_ observation: ObservationCD);
    @objc optional func moreActionsTapped(_ observation: ObservationCD);
    @objc optional func showFavorites(_ observation: ObservationCD);
    @objc optional func favoriteObservation(_ observation: ObservationCD, completion: ((ObservationCD?) -> Void)?);
    @objc optional func getDirectionsToObservation(_ observation: ObservationCD, sourceView: UIView?);
    @objc optional func copyLocation(_ locationString: String);
    @objc optional func makeImportant(_ observation: ObservationCD, reason: String);
    @objc optional func removeImportant(_ observation: ObservationCD);
    @objc optional func editObservation(_ observation: ObservationCD);
    @objc optional func deleteObservation(_ observation: ObservationCD);
    @objc optional func cancelAction();
    @objc optional func reorderForms(_ observation: ObservationCD);
    @objc optional func viewUser(_ user: User);
}
