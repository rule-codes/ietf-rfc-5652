import IETF_RFC_5652
import IETF_RFC_5652_Test_Support
import Testing

@Suite struct `IETF.RFC.5652.Laws Tests` {
    @Test
    func `an attribute value reads back as it was appended`() throws {
        #expect(try CMS.Laws.value(CMS.ContentType.data))
        #expect(try CMS.Laws.value(CMS.MessageDigest([1, 2, 3])))
    }
}
