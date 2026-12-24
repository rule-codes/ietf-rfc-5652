import Byte
import IETF_RFC_5280
import IETF_RFC_5652
import IETF_RFC_8017
import ISO_8824_1
import ISO_8825_1
import NIST_FIPS_180
import NIST_FIPS_186
import Testing

typealias CMS = IETF.RFC.`5652`

enum Cryptography {}

extension Cryptography {
    static let sha256 = IETF.RFC.`5280`.AlgorithmIdentifier(algorithm: [2, 16, 840, 1, 101, 3, 4, 2, 1])

    static let ecdsa = IETF.RFC.`5280`.AlgorithmIdentifier(algorithm: [1, 2, 840, 10_045, 4, 3, 2])

    static let rsa = IETF.RFC.`5280`.AlgorithmIdentifier(algorithm: [1, 2, 840, 113_549, 1, 1, 1])

    static let sha1 = IETF.RFC.`8017`.Hash(
        outputLength: 20,
        prefix: [0x30, 0x21, 0x30, 0x09, 0x06, 0x05, 0x2b, 0x0e, 0x03, 0x02, 0x1a, 0x05, 0x00, 0x04, 0x14]
    ) { bytes in
        let span = NIST.FIPS.`180`.SHA1.digest(bytes.span.bytes).span
        return span.indices.map { span[$0].underlying }
    }

    static func hash(_ algorithm: IETF.RFC.`5280`.AlgorithmIdentifier) -> IETF.RFC.`8017`.Hash? {
        switch algorithm.algorithm {
        case sha256.algorithm: .sha256
        case [1, 3, 14, 3, 2, 26]: sha1
        default: nil
        }
    }

    static func digest(_ algorithm: IETF.RFC.`5280`.AlgorithmIdentifier, _ bytes: [UInt8]) -> [UInt8]? {
        hash(algorithm)?(bytes)
    }

    static func verifier(_ certificate: IETF.RFC.`5280`.Certificate) -> (CMS.SignerInfo, [UInt8]) -> Bool {
        let key = Array(certificate.tbsCertificate.subjectPublicKeyInfo.subjectPublicKey.bytes)
        return { signer, bytes in
            do {
                if signer.signatureAlgorithm.algorithm == ecdsa.algorithm {
                    let signature = try NIST.FIPS.`186`.ECDSA.P256.Signature(der: signer.signature)
                    return try NIST.FIPS.`186`.ECDSA.P256.PublicKey(uncompressed: key).isValidSignature(signature, for: bytes)
                }
                guard let hash = hash(signer.digestAlgorithm) else { return false }
                return IETF.RFC.`8017`.RSASSA.PKCS1(hash)
                    .verify(signer.signature, for: bytes, key: try IETF.RFC.`8017`.Key(derEncoded: key))
            } catch {
                return false
            }
        }
    }

    static func p256(_ bytes: [UInt8]) -> [UInt8]? {
        do {
            let scalar = try ISO.`8825`.`1`.DER.sequence(ISO.`8825`.`1`.DER.parse(Fixture.p256Key), identifier: .sequence) {
                (nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator) throws(ISO.`8824`.`1`.Error) in
                _ = try Int(derEncoded: &nodes)
                let key = try ISO.`8824`.`1`.OctetString(derEncoded: &nodes)
                while nodes.next() != nil {}
                return Array(key.bytes)
            }
            return try NIST.FIPS.`186`.ECDSA.P256.PrivateKey(rawRepresentation: scalar).signature(for: bytes).der()
        } catch {
            return nil
        }
    }

    static func rsa(_ bytes: [UInt8]) -> [UInt8]? {
        do {
            return IETF.RFC.`8017`.RSASSA.PKCS1(.sha256)
                .sign(bytes, key: try IETF.RFC.`8017`.PrivateKey(derEncoded: Fixture.rsaKey))
        } catch {
            return nil
        }
    }

    static func der(_ value: some ISO.`8825`.`1`.DER.Serializable) throws -> [UInt8] {
        var coder = ISO.`8825`.`1`.DER.Serializer()
        try coder.serialize(value)
        return coder.serializedBytes
    }

    static func signedData(_ bytes: [UInt8]) throws -> CMS.SignedData {
        guard case .signedData(let data) = try CMS.ContentInfo(berEncoded: bytes) else {
            throw ISO.`8824`.`1`.Error.invalidASN1Object(reason: "Not signed data")
        }
        return data
    }
}

extension NIST.FIPS.`186`.ECDSA.P256.Signature {
    init(der bytes: [UInt8]) throws {
        let numbers = try ISO.`8825`.`1`.DER.sequence(ISO.`8825`.`1`.DER.parse(bytes), identifier: .sequence) {
            (nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator) throws(ISO.`8824`.`1`.Error) in
            [try ArraySlice<UInt8>(derEncoded: &nodes), try ArraySlice<UInt8>(derEncoded: &nodes)]
        }
        try self.init(
            rawRepresentation: numbers.flatMap { number in
                let significant = number.drop { $0 == 0 }
                return [UInt8](repeating: 0, count: 32 - significant.count) + significant
            }
        )
    }

    func der() throws -> [UInt8] {
        var coder = ISO.`8825`.`1`.DER.Serializer()
        try coder.appendConstructedNode(identifier: .sequence) { (coder: inout ISO.`8825`.`1`.DER.Serializer) throws(ISO.`8824`.`1`.Error) in
            for number in [r, s] {
                let significant = Array(number.drop { $0 == 0 })
                let content = significant.first.map { $0 >= 0x80 } == true ? [0] + significant : significant
                coder.appendPrimitiveNode(identifier: .integer) { bytes in bytes += content }
            }
        }
        return coder.serializedBytes
    }
}
