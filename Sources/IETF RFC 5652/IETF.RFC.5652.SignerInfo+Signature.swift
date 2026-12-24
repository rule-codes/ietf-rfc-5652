public import IETF_RFC_5280
import ISO_8824_1
import ISO_8825_1

extension IETF.RFC.`5652`.SignerInfo {
    public init(
        signing content: [UInt8],
        type: IETF.RFC.`5652`.ContentType = .data,
        sid: IETF.RFC.`5652`.SignerIdentifier,
        digestAlgorithm: IETF.RFC.`5280`.AlgorithmIdentifier,
        signedAttrs: IETF.RFC.`5652`.Attributes? = IETF.RFC.`5652`.Attributes(),
        signatureAlgorithm: IETF.RFC.`5280`.AlgorithmIdentifier,
        unsignedAttrs: IETF.RFC.`5652`.Attributes? = nil,
        digesting digest: (IETF.RFC.`5280`.AlgorithmIdentifier, [UInt8]) -> [UInt8]?,
        signing sign: ([UInt8]) -> [UInt8]?
    ) throws(Error) {
        var attributes = signedAttrs
        if attributes != nil {
            guard let octets = digest(digestAlgorithm, content) else { throw .digestAlgorithm(digestAlgorithm) }
            do throws(ISO.`8824`.`1`.Error) {
                try attributes?.append(type)
                try attributes?.append(IETF.RFC.`5652`.MessageDigest(octets))
            } catch {
                throw .encoding(error)
            }
        }
        let bytes = try Self.bytes(signing: content, type: type, with: attributes)
        guard let signature = sign(bytes) else { throw .signature }
        self.init(
            version: sid.version,
            sid: sid,
            digestAlgorithm: digestAlgorithm,
            signedAttrs: attributes,
            signatureAlgorithm: signatureAlgorithm,
            signature: signature,
            unsignedAttrs: unsignedAttrs
        )
    }

    public func bytes(signing content: [UInt8], type: IETF.RFC.`5652`.ContentType = .data) throws(Error) -> [UInt8] {
        try Self.bytes(signing: content, type: type, with: self.signedAttrs)
    }

    public func verify(
        _ content: [UInt8],
        type: IETF.RFC.`5652`.ContentType = .data,
        digesting digest: (IETF.RFC.`5280`.AlgorithmIdentifier, [UInt8]) -> [UInt8]?,
        verifying signature: (IETF.RFC.`5652`.SignerInfo, [UInt8]) -> Bool
    ) throws(Error) {
        let bytes = try self.bytes(signing: content, type: type)
        if let attributes = self.signedAttrs {
            guard let octets = digest(self.digestAlgorithm, content) else {
                throw .digestAlgorithm(self.digestAlgorithm)
            }
            let stated = try Self.attribute { () throws(IETF.RFC.`5652`.Attributes.Error) in
                try attributes.value(of: IETF.RFC.`5652`.MessageDigest.self)
            }
            guard stated.octets == octets else { throw .messageDigest }
        }
        guard signature(self, bytes) else { throw .signature }
    }
}

extension IETF.RFC.`5652`.SignerInfo {
    static func bytes(
        signing content: [UInt8],
        type: IETF.RFC.`5652`.ContentType,
        with attributes: IETF.RFC.`5652`.Attributes?
    ) throws(Error) -> [UInt8] {
        guard let attributes else {
            guard type == .data else { throw .attributesMissing }
            return content
        }
        let stated = try Self.attribute { () throws(IETF.RFC.`5652`.Attributes.Error) in
            _ = try attributes.value(of: IETF.RFC.`5652`.MessageDigest.self)
            _ = try attributes.optional(IETF.RFC.`5652`.SigningTime.self)
            return try attributes.value(of: IETF.RFC.`5652`.ContentType.self)
        }
        guard stated == type else { throw .contentType(stated) }
        var coder = ISO.`8825`.`1`.DER.Serializer()
        do throws(ISO.`8824`.`1`.Error) {
            try coder.serialize(attributes)
        } catch {
            throw .encoding(error)
        }
        return coder.serializedBytes
    }

    static func attribute<Value>(_ read: () throws(IETF.RFC.`5652`.Attributes.Error) -> Value) throws(Error) -> Value {
        do throws(IETF.RFC.`5652`.Attributes.Error) {
            return try read()
        } catch {
            throw .attribute(error)
        }
    }
}
