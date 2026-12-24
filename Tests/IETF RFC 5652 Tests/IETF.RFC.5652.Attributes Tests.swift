import IETF_RFC_5280
import IETF_RFC_5652
import ISO_8824_1
import ISO_8825_1
import Testing

@Suite
struct `IETF.RFC.5652.Attributes Tests` {}

extension `IETF.RFC.5652.Attributes Tests` {
    @Test
    func `the attributes openssl signs are read as types`() throws {
        let signer = try #require(try Cryptography.signedData(Fixture.attached).signerInfos.first)
        let attributes = try #require(signer.signedAttrs)

        #expect(try attributes.value(of: CMS.ContentType.self) == .data)
        #expect(try attributes.value(of: CMS.MessageDigest.self).octets == Cryptography.digest(Cryptography.sha256, Fixture.content))
        #expect(try attributes.value(of: CMS.SigningTime.self).time.year >= 2026)
        #expect(attributes.elements.count == 4)
    }

    @Test
    func `a missing, repeated or malformed attribute is named`() throws {
        var attributes = CMS.Attributes()
        let type = CMS.MessageDigest.attributeType

        #expect(try attributes.optional(CMS.MessageDigest.self) == nil)
        #expect(throws: CMS.Attributes.Error.missing(type)) { try attributes.value(of: CMS.MessageDigest.self) }
        try attributes.append(CMS.MessageDigest([1]))
        #expect(try attributes.value(of: CMS.MessageDigest.self) == CMS.MessageDigest([1]))
        try attributes.append(CMS.MessageDigest([1]))
        #expect(throws: CMS.Attributes.Error.repeated(type)) { try attributes.value(of: CMS.MessageDigest.self) }
        let digest = try ISO.`8825`.`1`.`Any`(erasing: CMS.MessageDigest([1]))
        let number = try ISO.`8825`.`1`.`Any`(erasing: 1)
        for values in [[], [number], [digest, digest]] {
            let malformed = CMS.Attributes([IETF.RFC.`5280`.Attribute(type: type, values: values)])
            #expect(throws: CMS.Attributes.Error.malformed(type)) { try malformed.value(of: CMS.MessageDigest.self) }
        }
    }

    @Test
    func `an empty set of attributes is refused`() {
        #expect(throws: ISO.`8824`.`1`.Error.self) { try CMS.Attributes(derEncoded: [0x31, 0x00]) }
    }
}
