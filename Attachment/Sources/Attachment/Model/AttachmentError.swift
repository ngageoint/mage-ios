import Foundation
import SendableExtensions

enum AttachmentError: Error, Sendable {
    case unknown
    case uploadFailedWithCode(statusCode: Int, json: [String: SendableValue]?)
    case error(error: Error)
    case noResponse
}

extension AttachmentError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .unknown:
            return "Unkonwn error"
        case .uploadFailedWithCode(let statusCode, let json):
            return "Non 200 response code: \(statusCode): \(json ?? [:])"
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
