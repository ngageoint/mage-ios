//
//  DataConnectionUtilities.m
//  mage-ios-sdk
//
//  Created by Daniel Barela on 2/7/20.
//  Copyright © 2020 National Geospatial-Intelligence Agency. All rights reserved.
//

import Foundation
import SystemConfiguration
import SystemConfiguration.CaptiveNetwork
import Network

@objc public enum ConnectionType : Int {
    case unknown
    case none
    case cell
    case wiFi
    case wiredEthernet
    case loopback
}

@objc public enum WIFIRestrictionType : Int {
    case NoRestrictions
    case OnlyTheseWifiNetworks
    case NotTheseWifiNetworks
}

@objc public enum NetworkAllowType : Int {
    case all
    case wiFiOnly
    case none
}

@MainActor
@objc public final class DataConnectionUtilities: NSObject, Sendable {
    
    @objc public static let shared = DataConnectionUtilities(
        userDefaults: .standard
    )
    
    let monitor = NWPathMonitor()
    let queue = DispatchQueue.global(qos: .background)
    let userDefaults: UserDefaultsActor
    let wifiSsidProvider: @Sendable () -> String?
    
    public internal(set) var currentConnectionType: ConnectionType = .unknown
    public init(
        userDefaults: UserDefaults,
        wifiSsidProvider: @escaping @Sendable () -> String? = DataConnectionUtilities.liveWifiSsid
    ) {
        self.userDefaults = UserDefaultsActor(userDefaults: userDefaults)
        self.wifiSsidProvider = wifiSsidProvider
        
        super.init()
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.updateConnectionType(path)
            }
        }
        monitor.start(queue: queue)
    }
    
    func updateConnectionType(_ path: NWPath) {
        if path.status == .satisfied {
            if path.usesInterfaceType(.wifi) {
                self.currentConnectionType = .wiFi
            } else if path.usesInterfaceType(.cellular) {
                self.currentConnectionType = .cell
            } else if path.usesInterfaceType(.wiredEthernet) {
                self.currentConnectionType = .wiredEthernet
            } else if path.usesInterfaceType(.loopback) {
                self.currentConnectionType = .loopback
            } else {
                self.currentConnectionType = .unknown
            }
        } else {
            self.currentConnectionType = .none
        }
    }
    
    @objc public func connectionType() -> ConnectionType {
        return currentConnectionType
    }
    
    @objc public func getCurrentWifiSsid() -> String? {
        if connectionType() != .wiFi {
            return nil
        }
        return wifiSsidProvider()
    }
    
    nonisolated
    public static func liveWifiSsid() -> String? {
        guard let interfaceNames = CNCopySupportedInterfaces() as? [String] else {
            return nil
        }
        let ssids: [String] = interfaceNames.compactMap { name in
            guard let info = CNCopyCurrentNetworkInfo(name as CFString) as? [String:AnyObject] else {
                return nil
            }
            guard let ssid = info[kCNNetworkInfoKeySSID as String] as? String else {
                return nil
            }
            return ssid
        }
        
        if !ssids.isEmpty {
            return ssids[0]
        }
        return nil
    }
    
    func currentWiFiAllowed() -> Bool {
        let wifiNetworkRestrictionType = userDefaults.userDefaults.wifiNetworkRestrictionType
        
        if wifiNetworkRestrictionType == .NoRestrictions {
            return true
        }
        
        let currentSSID = getCurrentWifiSsid()
        if (wifiNetworkRestrictionType == .OnlyTheseWifiNetworks) {
            if let currentSSID, userDefaults.userDefaults.wifiWhitelist.contains(currentSSID) {
                return true
            }
        } else if (wifiNetworkRestrictionType == .NotTheseWifiNetworks) {
            if let currentSSID {
                return !userDefaults.userDefaults.wifiBlacklist.contains(currentSSID)
            } else {
                return false
            }
        }
        return false
    }
    
    func shouldPerformNetworkOperation(_ preferencesKey: String) -> Bool {
        let networkOption = userDefaults.integer(forKey: preferencesKey)
        guard let networkAllowType = NetworkAllowType(rawValue: networkOption) else {
            return false
        }
        
        if networkAllowType == .all {
            return true
        } else if networkAllowType == .wiFiOnly {
            if connectionType() == .wiFi {
                return currentWiFiAllowed()
            } else {
                return false
            }
        } else if networkAllowType == .none {
            return false
        }
        return false
    }
    
    public func shouldPushObservations() -> Bool {
        return shouldPerformNetworkOperation("observationPushNetworkOption");
    }
    
    public func shouldFetchObservations() -> Bool {
        return shouldPerformNetworkOperation("observationFetchNetworkOption");
    }
    
    @objc public func shouldPushLocations() -> Bool {
        return shouldPerformNetworkOperation("locationPushNetworkOption");
    }
    
    public func shouldFetchLocations() -> Bool {
        return shouldPerformNetworkOperation("locationFetchNetworkOption");
    }
    
    public func shouldFetchUsers() -> Bool {
        return shouldPerformNetworkOperation("locationFetchNetworkOption");
    }
    
    @objc public func shouldPushAttachments() -> Bool {
        return shouldPerformNetworkOperation("attachmentPushNetworkOption");
    }
    
    public func shouldFetchAttachments() -> Bool {
        return shouldPerformNetworkOperation("attachmentFetchNetworkOption");
    }
    
    public func shouldFetchAvatars() -> Bool {
        return shouldPerformNetworkOperation("attachmentFetchNetworkOption");
    }
    
    public func getAttachmentPushFrequency() -> Duration {
        Duration.seconds(userDefaults.userDefaults.attachmentPushFrequency)
    }
    
}
