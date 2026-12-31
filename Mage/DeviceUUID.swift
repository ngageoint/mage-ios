import Foundation
import Security

@objcMembers
final class DeviceUUID: NSObject {
    
    // MARK: - Constants
    
    private static let keyChainService = "mil.nga.giat.mage.uuid"
    
    // MARK: - UUID
    
    static func retrieveDeviceUUID() -> UUID? {
        var uuidString = retrieveUUIDFromKeyChain()
        
        // Failed to read the UUID from the Keychain, so create a new UUID and store it.
        if uuidString?.isEmpty ?? true {
            uuidString = persistUUIDToKeyChain()
        }
        
        guard let uuidString else {
            return nil
        }
        
        return UUID(uuidString: uuidString)
    }
    
    // MARK: - Keychain
    
    private static func retrieveUUIDFromKeyChain() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keyChainService,
            kSecMatchLimit as String: kSecMatchLimitOne,
            kSecReturnAttributes as String: true
        ]
        
        var attributesRef: CFTypeRef?
        
        let result = SecItemCopyMatching(
                                         query as CFDictionary,
                                         &attributesRef
                                         )
        
        guard result == errSecSuccess,
        let attributes = attributesRef as? [String: Any] else {
            return nil
        }
        
        var valueQuery = attributes
        valueQuery[kSecClass as String] = kSecClassGenericPassword
        valueQuery[kSecReturnData as String] = true
        
        var passwordDataRef: CFTypeRef?
        
        let valueResult = SecItemCopyMatching(
                                              valueQuery as CFDictionary,
                                              &passwordDataRef
                                              )
        
        guard valueResult == errSecSuccess,
        let passwordData = passwordDataRef as? Data else {
            return nil
        }
        
        return String(data: passwordData, encoding: .utf8)
    }
    
    private static func persistUUIDToKeyChain() -> String? {
        // Generate the new UUID.
        let uuid = UUID()
        let uuidString = uuid.uuidString
        
        // Now store it in the Keychain.
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keyChainService,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
            kSecValueData as String: Data(uuidString.utf8)
        ]
        
        let result = SecItemAdd(
                                query as CFDictionary,
                                nil
                                )
        
        guard result == errSecSuccess else {
            NSLog(
                  "ERROR: Couldn't add to the Keychain. Result = %d; Query = %@",
                  result,
                  query as NSDictionary
                  )
            return nil
        }
        
        return uuidString
    }
}
