extension IETF.RFC.`5652`.SignedData {
    @frozen public enum Error: Swift.Error, Hashable {
        case contentMissing
        case contentRepeated
        case signer(IETF.RFC.`5652`.SignerInfo.Error)
    }
}
