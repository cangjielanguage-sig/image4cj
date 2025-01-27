package image4cj.internals.imageutil
import std.io.*
import std.os.posix.*

@Test
public class Test0001 {
    @TestCase
    func testArrayEquals(): Unit {
        let a: Array<UInt8> = [1,2,3]
        let b: Array<UInt8> = [1,2,3]
        let c: Array<UInt8> = [3,4,5]
        @Assert(arrayEquals(a,b), true)
        @Assert(arrayEquals(a,c), false)
        
    }

    @TestCase
    func testBitsReverse8(): Unit {
        let x: UInt8 = UInt8(12)
        @Assert(bitsReverse8(x), 48)
    }

    @TestCase
    func testBitsReverse16(): Unit {
        let x: UInt16 = UInt16(12)
        @Assert(bitsReverse16(x), 12288)
    }
}

