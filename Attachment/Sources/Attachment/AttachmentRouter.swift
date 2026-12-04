import Foundation
import Alamofire
import APIRouter
import ServerDTO

struct AttachmentRouter: URLRequestConvertible, Sendable {
    let baseURL: URL
    
    init(baseURL: URL, endpoint: Endpoint) {
        self.baseURL = baseURL
        self.endpoint = endpoint
    }
    
    enum Endpoint: Sendable {
        case deleteAttachment(eventId: EventID, observationRemoteId: ObservationID, attachmentRemoteId: String)
        case uploadAttachment(eventId: EventID, observationRemoteId: ObservationID, attachmentRemoteId: String)
        
        var method: HTTPMethod {
            switch self {
            case .deleteAttachment:
                return .delete
            case .uploadAttachment:
                return .put
            }
        }
        
        var path: String {
            switch self {
            case .deleteAttachment(let eventId, let observationRemoteId, let attachmentRemoteId):
                return "api/events/\(eventId.rawValue)/observations/\(observationRemoteId.rawValue)/attachments/\(attachmentRemoteId)"
            case .uploadAttachment(let eventId, let observationRemoteId, let attachmentRemoteId):
                return "api/events/\(eventId.rawValue)/observations/\(observationRemoteId.rawValue)/attachments/\(attachmentRemoteId)"
            }
        }
        
        var parameters: Parameters? {
            switch self {
            case .deleteAttachment(_, _, _):
                return nil
            case .uploadAttachment(_, _, _):
                return nil
            }
        }
    }

    let endpoint: Endpoint

    var path: String { endpoint.path }
    var method: HTTPMethod { endpoint.method }
    var parameters: Parameters? { endpoint.parameters }

    func asURLRequest() throws -> URLRequest {
        var urlRequest = URLRequest(url: baseURL.appendingPathComponent(path))
        urlRequest.httpMethod = method.rawValue

        urlRequest = try URLEncoding.default.encode(urlRequest, with: parameters)

        return urlRequest
    }
}
