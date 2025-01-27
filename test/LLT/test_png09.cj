// DEPENDENCE: img-png-test0001.png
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
from image import png.*

class MEncoderBufferPool <: png.EncoderBufferPool {
    var buf: ?EncoderBuffer = None

    init() {}
    init(buf: ?EncoderBuffer) {
        this.buf = buf
    }

    public func get(): ?EncoderBuffer {
        buf
    }

    public func put(e: EncoderBuffer): Unit {
        buf = e
    }
}

main() {
    var path: String = getcwd()
    try {
        png.Encoder().encode(
            File("${path}/img-png-test0001.png", CreateOrTruncate(true)),
            image.RGBA(Rectangle(0, 0, 0, 0))
        )
    } catch (e: Exception) {
        // e.printStackTrace()
    }
    try {
        let encoder = png.Encoder()
        encoder.bufferPool = MEncoderBufferPool()
        encoder.encode(File("${path}/img-png-test0001.png", CreateOrTruncate(true)), image.RGBA(Rectangle(0, 0, 1, 1)))
    } catch (e: Exception) {
        // e.printStackTrace()
    }
    try {
        let encoder = png.Encoder()
        encoder.bufferPool = MEncoderBufferPool(EncoderBuffer())
        encoder.encode(File("${path}/img-png-test0001.png", CreateOrTruncate(true)), image.RGBA(Rectangle(0, 0, 1, 1)))
    } catch (e: Exception) {
        // e.printStackTrace()
    }
    try {
        let f = File("${path}/img-png-test0001.png", CreateOrTruncate(true))
        f.close()
        png.Encoder().encode(f, image.RGBA(Rectangle(0, 0, 1, 1)))
    } catch (e: Exception) {
        // e.printStackTrace()
    }
    try {
        let f = File("${path}/img-png-test0001.png", CreateOrTruncate(true))
        png.Encoder().encode(f, image.Paletted(Rectangle(0, 0, 1, 1),color.Palette(0, {n=>color.RGBAC(0,0,0,0)})))
    } catch (e: Exception) {
        // e.printStackTrace()
    }
    try {
       let encoder = png.EncoderBuffer()
       encoder.write([], 0, 0)
       encoder.write([])
    } catch (e: Exception) {
        // e.printStackTrace()
    }
    try {
        let f = File("${path}/img-png-test0001.png", CreateOrTruncate(true))
        let encoder = png.Encoder()
        encoder.compressionLevel = NoCompression
        encoder.encode(f, image.RGBA(Rectangle(0, 0, 1, 1)))
    } catch (e: Exception) {
        // e.printStackTrace()
    }
    try {
        let f = File("${path}/img-png-test0001.png", CreateOrTruncate(true))
        let encoder = png.Encoder()
        encoder.compressionLevel = BestSpeed
        encoder.encode(f, image.RGBA(Rectangle(0, 0, 1, 1)))
    } catch (e: Exception) {
        // e.printStackTrace()
    }
    try {
        let f = File("${path}/img-png-test0001.png", CreateOrTruncate(true))
        let encoder = png.Encoder()
        encoder.compressionLevel = BestCompression
        encoder.encode(f, image.RGBA(Rectangle(0, 0, 1, 1)))
    } catch (e: Exception) {
        // e.printStackTrace()
    }
    0
}
