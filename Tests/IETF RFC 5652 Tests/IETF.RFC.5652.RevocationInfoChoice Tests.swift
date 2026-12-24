import IETF_RFC_5652
import ISO_8824_1
import ISO_8825_1
import Testing

@Suite
struct `IETF.RFC.5652.RevocationInfoChoice Tests` {}

extension `IETF.RFC.5652.RevocationInfoChoice Tests` {
    @Test
    func `another form of revocation information is kept`() throws {
        let bytes = Fixture.octets("a103020101")
        let choice = try CMS.RevocationInfoChoice(derEncoded: bytes)

        #expect(choice == .other(try ISO.`8825`.`1`.`Any`(derEncoded: bytes)))
        #expect(try Cryptography.der(choice) == bytes)
        #expect(throws: ISO.`8824`.`1`.Error.self) {
            try CMS.RevocationInfoChoice(derEncoded: Fixture.octets("a203020101"))
        }
    }
}
