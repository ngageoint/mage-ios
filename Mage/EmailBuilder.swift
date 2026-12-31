import Foundation

final class EmailBuilder {
    
    // MARK: - Properties
    
    var message: String
    var username: String?
    var strategy: String?
    var subject: String
    var body: String
    
    // MARK: - Initialization
    
    init(message: String, andUsername username: String?, andStrategy strategy: String?) {
        self.message = message
        self.username = username
        self.strategy = strategy
        self.subject = ""
        self.body = ""
    }
    
    // MARK: - Build
    
    func build() {
        if message.localizedCaseInsensitiveContains("device") {
            if message.localizedCaseInsensitiveContains("register") {
                subject += "Please Approve My MAGE Device"
            } else {
                subject += "Device ID issue"
            }
        } else {
            if message.localizedCaseInsensitiveContains("approved")
                || message.localizedCaseInsensitiveContains("activate") {
                    subject += "Please Activate My MAGE Account"
                } else if message.localizedCaseInsensitiveContains("disabled") {
                    subject += "Please Enable My MAGE Account"
                } else if message.localizedCaseInsensitiveContains("locked") {
                    subject += "Please Unlock My MAGE Account"
                } else {
                    subject += "User Sign-In Issue"
                }
        }
        
        if let username, !username.isEmpty {
            body += "Username: "
            body += username
            body += "\n\n"
        }
        
        if let strategy, !strategy.isEmpty {
            body += "Authentication Method: "
            body += strategy
            body += "\n"
        }
        
        body += "Message: "
        body += message
    }
}
