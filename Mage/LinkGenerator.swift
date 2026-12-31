import Foundation

final class LinkGenerator {
    
    // MARK: - Email
    
    static func emailLink(
        withMessage message: String,
        andUsername username: String?,
        andStrategy strategy: String?
    ) -> String? {
        let defaults = UserDefaults.standard
        let email = defaults.value(forKeyPath: "contactInfoEmail") as? String
        
        guard let email, !email.isEmpty else {
            return nil
        }
        
        let builder = EmailBuilder(
            message: message,
            andUsername: username,
            andStrategy: strategy
        )
        
        builder.build()
        
        let encodedTo = email.addingPercentEncoding(
            withAllowedCharacters: .urlFragmentAllowed
        )
        
        let encodedSubject = builder.subject.addingPercentEncoding(
            withAllowedCharacters: .urlFragmentAllowed
        )
        
        let encodedBody = builder.body.addingPercentEncoding(
            withAllowedCharacters: .urlFragmentAllowed
        )
        
        guard let encodedTo, let encodedSubject, let encodedBody else {
            return nil
        }
        
        var url = "mailto:"
        url += encodedTo
        url += "?subject="
        url += encodedSubject
        url += "&body="
        url += encodedBody
        
        return url
    }
    
    // MARK: - Phone
    
    static func phoneLink() -> String? {
        let defaults = UserDefaults.standard
        let phone = defaults.value(forKeyPath: "contactInfoPhone") as? String
        
        guard let phone, !phone.isEmpty,
              let encodedPhone = phone.addingPercentEncoding(
                withAllowedCharacters: .urlFragmentAllowed
              ) else {
            return nil
        }
        
        return "tel:" + encodedPhone
    }
}
