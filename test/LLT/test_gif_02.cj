// DEPENDENCE: img-gif-test0001.gif
// DEPENDENCE: img-jpeg-test0001.jpg
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
import std.io.*
import std.fs.*
import std.os.posix.*
from image import image4cj.color.*
from image import image4cj.color.palette.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*
from image import image4cj.gif.*

main() {
    var path: String = getcwd()

    gif.decode(File("${path}/img-gif-test0001.gif", Open(true, true)))
    gif.decodeConfig(File("${path}/img-gif-test0001.gif", Open(true, true)))

    try {
        let f = File("${path}/img-gif-test0001.gif", Open(true, true))
        f.close()
        gif.decode(f)
        ()
    } catch (e: Exception) {
        e.printStackTrace()
    }
    try {
        let f = File("${path}/img-jpeg-test0001.jpg", Open(true, true))
        gif.decode(f)
        ()
    } catch (e: Exception) {
        e.printStackTrace()
    }
    func testDecode(buf: Array<UInt8>) {
        var f = File("${path}/img-jpeg-test0001.jpg", CreateOrTruncate(true))
        try {
            f.write(buf)
            f.close()
            f = File("${path}/img-jpeg-test0001.jpg", Open(true, true))
            gif.decode(f)
            ()
        } catch (e: Exception) {
            e.printStackTrace()
        } finally {
            f.close()
        }
    }
    testDecode([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0])
    testDecode([0x47, 0x49, 0x46, 0x38, 0x37, 0x61, 0, 0, 0, 0, 128, 0, 0, 0, 0, 0])
    testDecode([0x47, 0x49, 0x46, 0x38, 0x37, 0x61, 0, 0, 0, 0, 128, 1, 1, 1, 1, 1, 1, 1, 1, 1])
    testDecode([0x47, 0x49, 0x46, 0x38, 0x37, 0x61, 0, 0, 0, 0, 128, 1, 1, 1, 1, 1, 1, 1, 1, 0x21])
    testDecode([0x47, 0x49, 0x46, 0x38, 0x37, 0x61, 0, 0, 0, 0, 128, 1, 1, 1, 1, 1, 1, 1, 1, 0x21, 0x01])
    testDecode([0x47, 0x49, 0x46, 0x38, 0x37, 0x61, 0, 0, 0, 0, 128, 1, 1, 1, 1, 1, 1, 1, 1, 0x21, 0x01, 1, 1, 1, 1, 1,
        1, 1, 1, 1, 1, 1, 1, 1])
    testDecode([0x47, 0x49, 0x46, 0x38, 0x37, 0x61, 0, 0, 0, 0, 128, 1, 1, 1, 1, 1, 1, 1, 1, 0x21, 0x01, 1, 1, 1, 1, 1,
        1, 1, 1, 1, 1, 1, 1, 1, 1])
    testDecode([0x47, 0x49, 0x46, 0x38, 0x37, 0x61, 0, 0, 0, 0, 128, 1, 1, 1, 1, 1, 1, 1, 1, 0x21, 0xFF])
    testDecode([0x47, 0x49, 0x46, 0x38, 0x37, 0x61, 0, 0, 0, 0, 128, 1, 1, 1, 1, 1, 1, 1, 1, 0x21, 0xFF, 1])
    testDecode(
        [0x47, 0x49, 0x46, 0x38, 0x37, 0x61, 0, 0, 0, 0, 128, 1, 1, 1, 1, 1, 1, 1, 1, 0x21, 0xFF, 11, 0x4E, 0x45, 0x54,
        0x53, 0x43, 0x41, 0x50, 0x45, 0x32, 0x2E, 0x30])
    testDecode([0x47, 0x49, 0x46, 0x38, 0x37, 0x61, 0, 0, 0, 0, 128, 1, 1, 1, 1, 1, 1, 1, 1, 0x21, 0])

    0
}
