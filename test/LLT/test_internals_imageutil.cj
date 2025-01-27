// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
import std.io.*
import std.fs.*
import std.collection.*
from image import image4cj.color.*
from image import image4cj.color.palette.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*

main() {
    try {
        throw ErrUnexpectedEOF()
    } catch (e: Exception) {}
    try {
        throw ErrShortBuffer()
    } catch (e: Exception) {}
    try {
        throw ErrNoProgress()
    } catch (e: Exception) {}
    let sampleRatio = [
        YCbCrSubsampleRatio444,
        YCbCrSubsampleRatio422,
        YCbCrSubsampleRatio420,
        YCbCrSubsampleRatio440,
        YCbCrSubsampleRatio411,
        YCbCrSubsampleRatio410
    ]
    for (ratio in sampleRatio) {
        drawYCbCr(
            image.RGBA(Rectangle(0, 0, 10, 10)),
            Rectangle(0, 0, 10, 10),
            image.YCbCr(Rectangle(0, 0, 10, 10), ratio),
            Point()
        )
    }

    let bit = bitsReverse8(0)

    copy(ArrayList<UInt8>(), ArrayList<UInt8>())

    var bas = ByteBuffer()

    try {
        readFull(ByteBuffer(), [], min: 1)
    } catch (e: Exception) {}
    try {
        readFull(ByteBuffer(), [0], min: 1)
    } catch (e: Exception) {}
    try {
        bas.write([1])
        readFull(bas, [0], min: 2)
    } catch (e: Exception) {}
    readFullCustom(ByteBuffer(), [], min: 1)
    readFullCustom(ByteBuffer(), [0], min: 1)
    bas = ByteBuffer()
    bas.write([1])
    readFullCustom(bas, [0], min: 2)

    arrayEquals([],[])
    arrayEquals([],[1])
    arrayEquals([2],[1])

    let code = nilPoint.hashCode()

    0
}
