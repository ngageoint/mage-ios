import Foundation
import UIKit
import MapKit

@MainActor
public final class UserDefaultsActor {
    public let userDefaults: UserDefaults
    
    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }
    
    public func integer(forKey key: String) -> Int {
        userDefaults.integer(forKey: key)
    }
    
    public func setValue(_ value: Any?, forKey key: String) {
        userDefaults.setValue(value, forKey: key)
    }
}

@objc public extension UserDefaults {

    var attachmentPushFrequency: TimeInterval {
        get {
            return double(forKey: #function)
        }
        set {
            set(newValue, forKey: #function)
        }
    }
    
    var wifiNetworkRestrictionType: WIFIRestrictionType {
        get {
            return WIFIRestrictionType(rawValue: integer(forKey: #function)) ?? WIFIRestrictionType.NoRestrictions
        }
        set {
            set(newValue.rawValue, forKey: #function)
        }
    }
    
    var wifiWhitelist: [String] {
        get {
            return array(forKey: #function) as? [String] ?? []
        }
        set {
            set(newValue, forKey: #function)
        }
    }
    
    var wifiBlacklist: [String] {
        get {
            return array(forKey: #function) as? [String] ?? []
        }
        set {
            set(newValue, forKey: #function)
        }
    }
}

