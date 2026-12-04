
public enum AttachmentKey : String {
    case contentType
    case name
    case remotePath
    case size
    case url
    case id
    case action
    case remoteId
    case observationFormId
    case fieldName
    case dirty
    case localPath
    case lastModified
    case markedForDeletion
    case observationRemoteId
    
    public var key: String {
        return self.rawValue
    }
}
