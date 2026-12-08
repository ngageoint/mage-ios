
import Foundation

public struct AttachmentDTO: Codable, Sendable, Equatable {
    public let contentType: String?
    public let fieldName: String?
    public let id: String?
    public let name: String?
    public let observationFormId: ObservationFormID?
    public let oriented: Bool?
    public let url: String?
    public let size: Int?
    public let lastModified: String?
    public let localPath: String?
    
    public init(
        contentType: String? = nil,
        fieldName: String? = nil,
        id: String? = nil,
        name: String? = nil,
        observationFormId: ObservationFormID? = nil,
        oriented: Bool? = nil,
        url: String? = nil,
        size: Int? = nil,
        lastModified: String? = nil,
        localPath: String? = nil
    ) {
        self.contentType = contentType
        self.fieldName = fieldName
        self.id = id
        self.name = name
        self.observationFormId = observationFormId
        self.oriented = oriented
        self.url = url
        self.size = size
        self.lastModified = lastModified
        self.localPath = localPath
    }
    
    enum CodingKeys: CodingKey {
        case contentType
        case fieldName
        case id
        case name
        case observationFormId
        case oriented
        case url
        case size
        case lastModified
        case localPath
    }
    
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.contentType = try? container
            .decodeIfPresent(String.self, forKey: .contentType)
        self.fieldName = try? container
            .decodeIfPresent(String.self, forKey: .fieldName)
        self.id = try? container.decodeIfPresent(String.self, forKey: .id)
        self.name = try? container.decodeIfPresent(String.self, forKey: .name)
        self.observationFormId = try? container
            .decodeIfPresent(ObservationFormID.self, forKey: .observationFormId)
        if let boolOriented = try? container
            .decodeIfPresent(Bool.self, forKey: .oriented) {
            self.oriented = boolOriented
        } else if let intOriented = try? container
            .decodeIfPresent(Int.self, forKey: .oriented) {
            self.oriented = intOriented == 1 ? true : false
        } else {
            self.oriented = true
        }
        self.url = try? container.decodeIfPresent(String.self, forKey: .url)
        self.size = try? container.decodeIfPresent(Int.self, forKey: .size)
        self.lastModified = try? container
            .decodeIfPresent(String.self, forKey: .lastModified)
        self.localPath = try? container
            .decodeIfPresent(String.self, forKey: .localPath)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(contentType, forKey: .contentType)
        try container.encodeIfPresent(fieldName, forKey: .fieldName)
        try container.encodeIfPresent(id, forKey: .id)
        try container.encodeIfPresent(name, forKey: .name)
        try container.encodeIfPresent(observationFormId, forKey: .observationFormId)
        try container.encodeIfPresent(oriented, forKey: .oriented)
        try container.encodeIfPresent(url, forKey: .url)
        try container.encodeIfPresent(size, forKey: .size)
        try container.encodeIfPresent(lastModified, forKey: .lastModified)
    }
}
