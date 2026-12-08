import Foundation

enum AttachmentError: Error, Sendable {
    case unknown
    case uploadFailedWithCode(statusCode: Int, message: String?)
    case error(error: Error)
    case noResponse
}

extension AttachmentError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .unknown:
            return "Unkonwn error"
        case .uploadFailedWithCode(let statusCode, let message):
            if let message {
                return "Non 200 response code: \(statusCode): \(message)"
            }
            return "Non 200 response code: \(statusCode)"
        case .error(let error):
            return "Error: \(error.localizedDescription)"
        case .noResponse:
            return "Error uploading attachment: No response from server"
        }
    }
}

extension AttachmentError: Identifiable {
    var id: String? {
        errorDescription
    }
}
