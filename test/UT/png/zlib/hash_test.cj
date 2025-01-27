package image4cj.png.zlib

@Test
public class Test0001 {
    @TestCase
    func testAdler32Checksum(): Unit {
        let data: Array<UInt8> = [12,43,45,63]
        @Assert(adler32Checksum(data), 21889188)
    }

}

