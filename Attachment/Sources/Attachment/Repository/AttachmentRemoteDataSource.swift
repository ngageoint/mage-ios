import Foundation
import Alamofire
import APIRouter
import ServerDTO

typealias ProgressHandler = @Sendable (_ progress: Progress) -> Void

final class AttachmentRemoteDataSource: Sendable {
    let url: URL
    let session: TokenAPISession
    
    init(url: URL, session: TokenAPISession) {
        self.url = url
        self.session = session
    }
    
    func pushAttachment(
        data: Data,
        name: String,
        contentType: String = "application/octet-stream",
        observationRemoteId: ObservationID? = nil,
        attachmentRemoteId: String? = nil,
        eventId: EventID? = nil,
        closure: @escaping ProgressHandler
    ) async -> Result<AttachmentDTO, Error> {
        guard let observationRemoteId,
              let attachmentRemoteId,
              let eventId
        else {
            return .failure(AttachmentError.unknown)
        }
        
        let request = AttachmentRouter(baseURL: url, endpoint: .uploadAttachment(
            eventId: eventId,
            observationRemoteId: observationRemoteId,
            attachmentRemoteId: attachmentRemoteId
        ))
        
        let response = await session.session
            .upload(multipartFormData: { formData in
                formData.append(data, withName: "attachment", fileName: name, mimeType: contentType)
            }, with: request)
            .uploadProgress { progress in
                closure(progress)
            }
            .validate(session.validateResponse())
            .serializingDecodable(AttachmentDTO.self)
            .response

        if let statusCode = response.response?.statusCode, !(200..<300).contains(statusCode) {
            let message = response.data.flatMap { String(data: $0, encoding: .utf8) }
            return .failure(AttachmentError.uploadFailedWithCode(statusCode: statusCode, message: message))
        }

        switch response.result {
        case .success(let dto):
            return .success(dto)
        case .failure(let error):
            return .failure(error.underlyingError ?? error)
        }
    }
    
    func deleteAttachment(
        observationRemoteId: ObservationID? = nil,
        attachmentRemoteId: String? = nil,
        eventId: EventID? = nil
    ) async -> Result<Bool, Error> {
        guard let observationRemoteId = observationRemoteId,
              let eventId = eventId,
              let attachmentRemoteId = attachmentRemoteId
        else {
            return .failure(AttachmentError.unknown)
        }
        let delete = AttachmentRouter(baseURL: url, endpoint: .deleteAttachment(
            eventId: eventId,
            observationRemoteId: observationRemoteId,
            attachmentRemoteId: attachmentRemoteId
        ))
        
        do {
            let _ = try await session.session
                .request(delete)
                .validate(statusCode: 200..<300)
                .serializingString()
                .value
            return .success(true)
        } catch {
            return .failure(error.asAFError?.underlyingError ?? error)
        }
    }
}
