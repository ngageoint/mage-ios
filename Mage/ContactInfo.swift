import Foundation

@objcMembers
final class ContactInfo: NSObject {
    
    // MARK: - Properties
    
    var title: String?
    var message: String
    var username: String?
    var strategy: String?
    var detailedInfo: String?
    
    // MARK: - Initialization
    
    init(title: String?, andMessage message: String) {
        self.title = title
        self.message = message
    }
    
    init(title: String?, andMessage message: String, andDetailedInfo detailedInfo: String) {
        self.title = title
        self.message = message
        self.detailedInfo = detailedInfo
    }
    
    // MARK: - Message
    
    func messageWithContactInfo() -> NSAttributedString? {
        let htmlString = constructMessage()
        
        guard let data = htmlString.data(using: .unicode) else {
            return nil
        }
        
        return try? NSAttributedString(
                                       data: data,
                                       options: [.documentType: NSAttributedString.DocumentType.html],
                                       documentAttributes: nil
                                       )
    }
    
    private func constructMessage() -> String {
        let emailLink = LinkGenerator.emailLink(
                                                withMessage: message,
                                                andUsername: username,
                                                andStrategy: strategy
                                                )
        
        let phoneLink = LinkGenerator.phoneLink()
        
        var extendedMessage = ""
        
        if let title {
            extendedMessage += title
            extendedMessage += "<br /><br />"
        }
        
        extendedMessage += message
        
        if emailLink != nil || phoneLink != nil {
            extendedMessage += "<br /><br />"
            extendedMessage += "You may contact your MAGE administrator via "
            
            if let emailLink, !emailLink.isEmpty {
                extendedMessage += "<a href=\(emailLink)>Email</a>"
            }
            
            if let emailLink, !emailLink.isEmpty,
                let phoneLink, !phoneLink.isEmpty {
                    extendedMessage += " or "
                }
            
            if let phoneLink, !phoneLink.isEmpty {
                extendedMessage += "<a href=\(phoneLink)>Phone</a>"
            }
            
            extendedMessage += " for further assistance."
        }
        
        return extendedMessage
    }
}
