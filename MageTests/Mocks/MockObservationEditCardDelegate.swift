//
//  MockObservationDelegate.swift
//  MAGETests
//
//  Created by Daniel Barela on 11/5/20.
//  Copyright © 2020 National Geospatial Intelligence Agency. All rights reserved.
//

import Foundation
import Persistence

@testable import MAGE

class MockObservationEditCardDelegate: ObservationEditCardDelegate, FieldSelectionDelegate, ObservationEditListener {
    
    var addVoiceAttachmentCalled = false;
    var addVideoAttachmentCalled = false;
    var addCameraAttachmentCalled = false;
    var addGalleryAttachmentCalled = false;
    var deleteObservationCalled = false;
    var fieldSelectedCalled = false;
    var attachmentSelectedCalled = false;
    var addFormCalled = false;
    var saveObservationCalled = false;
    var cancelEditCalled = false;
    var launchFieldSelectionViewControllerCalled = false;
    var viewControllerToLaunch: UIViewController?;
    var reorderFormsCalled = false;
    
    var selectedAttachment: AttachmentCD?;
    var selectedField: [String : Any]?;
    var selectedFieldCurrentValue: Any?;
    var observationSaved: ObservationCD?;
    
    func addVoiceAttachment() {
        addVoiceAttachmentCalled = true;
    }
    
    func addVideoAttachment() {
        addVideoAttachmentCalled = true;
    }
    
    func addCameraAttachment() {
        addCameraAttachmentCalled = true;
    }
    
    func addGalleryAttachment() {
        addGalleryAttachmentCalled = true;
    }
    
    func deleteObservation() {
        deleteObservationCalled = true;
    }
    
    func fieldSelected(field: [String : Any], currentValue: Any?) {
        fieldSelectedCalled = true;
        selectedField = field;
    }
    
    func attachmentSelected(attachment: AttachmentCD) {
        attachmentSelectedCalled = true;
        selectedAttachment = attachment;
    }
    
    func addForm() {
        addFormCalled = true;
    }
    
    func saveObservation(observation: ObservationCD) {
        saveObservationCalled = true;
        observationSaved = observation;
    }
    
    func cancelEdit() {
        cancelEditCalled = true;
    }
    
    func reorderForms(observation: ObservationCD) {
        print("reorder forms called")
        reorderFormsCalled = true;
    }
    
    func fieldValueChanged(_ field: [String : Any], value: Any?) {
        
    }
    
    func launchFieldSelectionViewController(viewController: UIViewController) {
        launchFieldSelectionViewControllerCalled = true;
        viewControllerToLaunch = viewController;
    }
}
