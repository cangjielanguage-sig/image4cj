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
    let imageList = [
        gif.decode(File("${path}/img-gif-test0001.gif", Open(true, true))),
        image.RGBA(Rectangle(0, 0, 4, 4)),
        image.RGBA64(Rectangle(0, 0, 4, 4)),
        image.NRGBA(Rectangle(0, 0, 4, 4)),
        image.NRGBA64(Rectangle(0, 0, 4, 4)),
        image.Alpha(Rectangle(0, 0, 4, 4)),
        image.Alpha16(Rectangle(0, 0, 4, 4)),
        image.Gray(Rectangle(0, 0, 4, 4)),
        image.Gray16(Rectangle(0, 0, 4, 4)),
        image.Paletted(Rectangle(0, 0, 4, 4), color.Palette(4, {_ => color.GrayC(127)})),
        image.CMYK(Rectangle(0, 0, 4, 4)),
        image.YCbCr(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio444),
        image.YCbCr(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio422),
        image.YCbCr(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio420),
        image.YCbCr(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio440),
        image.YCbCr(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio411),
        image.YCbCr(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio410),
        image.NYCbCrA(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio444),
        image.NYCbCrA(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio422),
        image.NYCbCrA(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio420),
        image.NYCbCrA(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio440),
        image.NYCbCrA(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio411),
        image.NYCbCrA(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio410)
    ]
    let testFilePath = "./test-gif-img"
    func testDecode() {
        var imgFile = File(testFilePath, Open(true, true))
        if (imgFile.canRead()) {
            gif.decode(imgFile)
        }
        imgFile.close()
        imgFile = File(testFilePath, Open(true, true))
        if (imgFile.canRead()) {
            gif.decodeConfig(imgFile)
        }
        imgFile.close()
    }
    for (img in imageList) {
        try {
            var imgFile = File(testFilePath, CreateOrTruncate(true))
            if (imgFile.canWrite()) {
                gif.encode(imgFile, img, None)
            }
            imgFile.close()
            testDecode()
            imgFile = File(testFilePath, CreateOrTruncate(true))
            if (imgFile.canWrite()) {
                gif.encode(imgFile, img, gif.Options(100))
            }
            imgFile.close()
            testDecode()
            imgFile = File(testFilePath, CreateOrTruncate(true))
            if (imgFile.canWrite()) {
                gif.encode(imgFile, img, gif.Options(1))
            }
            imgFile.close()
            testDecode()
            imgFile = File(testFilePath, CreateOrTruncate(true))
            if (imgFile.canWrite()) {
                gif.encode(imgFile, img, gif.Options(1, None, None))
            }
            imgFile.close()
            testDecode()
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
    File.delete(testFilePath)

    try {
        let f = File("${path}/img-jpeg-test0001.jpg", Open(true, true))
        let g = gif.GifInfo()
        gif.encodeAll(f, g)
        ()
    } catch (e: Exception) {
        e.printStackTrace()
    }
    try {
        let f = File("${path}/img-jpeg-test0001.jpg", Open(true, true))
        let i: Array<image.Paletted> = [image.Paletted(Rectangle(0, 0, 1, 1), color.Palette(4, {_ => color.GrayC(127)}))]
        let d: Array<Int64> = []
        let di: Array<UInt8> = []
        gif.encodeAll(f, gif.GifInfo(i, d, 1, di, image.Config(), 1))
        ()
    } catch (e: Exception) {
        e.printStackTrace()
    }
    try {
        let f = File("${path}/img-jpeg-test0001.jpg", Open(true, true))
        let i: Array<image.Paletted> = [image.Paletted(Rectangle(0, 0, 1, 1), color.Palette(4, {_ => color.GrayC(127)}))]
        let d: Array<Int64> = [1]
        let di: Array<UInt8> = []
        gif.encodeAll(f, gif.GifInfo(i, d, 1, di, image.Config(), 1))
        ()
    } catch (e: Exception) {
        e.printStackTrace()
    }
    try {
        let f = File("${path}/img-jpeg-test0001.jpg", Open(true, true))
        let i: Array<image.Paletted> = [image.Paletted(Rectangle(0, 0, 1, 1), color.Palette(4, {_ => color.GrayC(127)}))]
        let d: Array<Int64> = [1]
        let di: Array<UInt8> = [1]
        gif.encodeAll(f, gif.GifInfo(i, d, 1, di, image.Config(), 1))
        ()
    } catch (e: Exception) {
        e.printStackTrace()
    }
    try {
        let f = File("${path}/img-jpeg-test0001.jpg", Open(true, true))
        let i: Array<image.Paletted> = [image.Paletted(Rectangle(0, 0, 1, 1), color.Palette(4, {_ => color.GrayC(127)}))]
        let d: Array<Int64> = [1]
        let di: Array<UInt8> = [1]
        let config = image.Config()
        config.colorModel = color.RGBAModel
        gif.encodeAll(f, gif.GifInfo(i, d, 1, di, config, 1))
        ()
    } catch (e: Exception) {
        e.printStackTrace()
    }
    try {
        let f = File("${path}/img-jpeg-test0001.jpg", Open(true, true))
        gif.encode(f, image.RGBA(Rectangle(0, 0, 1 << 16, 1)), gif.Options())
        ()
    } catch (e: Exception) {
        e.printStackTrace()
    }
    try {
        let f = File("${path}/img-jpeg-test0001.jpg", Open(true, true))
        gif.encode(f, MPaletted(Rectangle(0, 0, 1, 1), color.Palette(4, {_ => color.GrayC(127)})), gif.Options())
        ()
    } catch (e: Exception) {
        e.printStackTrace()
    }
    try {
        let f = File("${path}/img-jpeg-test0001.jpg", Open(true, true))
        gif.encode(
            f,
            image.Paletted(Rectangle(0, 0, 1, 1), color.Palette(4, {_ => color.GrayC(127)})),
            gif.Options(1, MQuantizer(), None)
        )
        ()
    } catch (e: Exception) {
        e.printStackTrace()
    }
    try {
        let f = File("${path}/img-jpeg-test0001.jpg", Open(true, true))
        gif.encode(
            f,
            image.Paletted(Rectangle(0, 0, 1, 1), color.Palette(4, {_ => color.GrayC(127)})),
            gif.Options(1, MQuantizer(), MDrawer())
        )
        ()
    } catch (e: Exception) {
        e.printStackTrace()
    }
    try {
        let f = File("${path}/img-jpeg-test0001.jpg", Open(true, true))
        gif.encode(f, MPaletted(Rectangle(-1, -1, 1, 1), color.Palette(4, {_ => color.GrayC(127)})), gif.Options())
        ()
    } catch (e: Exception) {
        e.printStackTrace()
    }
    0
}

class MDrawer <: drawer.Drawer {
    public func drawer(dst: ImageI, r: Rectangle, src: Image, sp: Point): (ImageI, Rectangle) {
        (dst, r)
    }
}

class MQuantizer <: drawer.Quantizer {
    public func quantize(p: color.Palette, m: Image): color.Palette {
        p
    }
}

func pixelBufferLength(bytesPerPixel: Int64, r: Rectangle, imageTypeName: String): Int64 {
    let totalLength = mul3NonNeg(bytesPerPixel, r.dx(), r.dy())
    if (totalLength < 0) {
        throw Exception("image: New ${imageTypeName} Rectangle has huge or negative dimensions")
    }
    return totalLength
}

func mul3NonNeg(x: Int64, y: Int64, z: Int64): Int64 {
    if ((x < 0) || (y < 0) || (z < 0)) {
        return -1
    }
    var (hi0, lo0) = mul64(UInt64(x), UInt64(y))
    if (hi0 != 0) {
        return -1
    }
    var (hi1, lo1) = mul64(lo0, UInt64(z))
    if (hi1 != 0) {
        return -1
    }
    let a = Int64(lo1)
    if ((a < 0) || (UInt64(a) != lo1)) {
        return -1
    }
    return a
}

func mul64(x: UInt64, y: UInt64): (UInt64, UInt64) {
    let mask32 = UInt64((1 << 32) - 1)
    let x0 = x & mask32
    let x1 = x >> 32
    let y0 = y & mask32
    let y1 = y >> 32
    let w0 = x0 * y0
    let t = x1 * y0 + (w0 >> 32)
    var w1 = t & mask32
    let w2 = t >> 32
    w1 += x0 * y1
    let hi = x1 * y1 + w2 + (w1 >> 32)
    let lo = x * y
    return (hi, lo)
}


class MPaletted <: RGBA64ImageI & ImageT & PalettedImage {
    /** 像素信息 */
    public var pix: Array<UInt8>

    /** 每像素信息位数 */
    public var stride: Int64 = 0

    /** 图片尺寸边界 */
    public var rect: Rectangle = Rectangle()

    /** 调色器 */
    public var palette: color.Palette = color.Palette()

    /**
     * The Function is init constructor
     *
     */
    public init() {
        this.pix = []
    }

    /**
     * The Function is init constructor
     *
     * @param pix of Array<UInt8> 像素信息
     * @param stride of Int64 每像素信息位数
     * @param rect of Rectangle 图片尺寸边界
     * @param palette of color.Palette 调色器
     */
    public init(pix: Array<UInt8>, stride: Int64, rect: Rectangle, palette: color.Palette) {
        this.pix = pix
        this.stride = stride
        this.rect = rect
        this.palette = palette
    }

    /**
     * The Function is init constructor
     *
     * @param r of Rectangle 图片尺寸边界
     * @param palette of color.Palette 调色器
     */
    public init(r: Rectangle, palette: color.Palette) {
        this(Array<UInt8>(pixelBufferLength(1, r, "Paletted"), {_ => 0}), 1 * r.dx(), r, palette)
    }

    /**
     * The Function is init constructor
     *
     * @param palette of color.Palette 调色器
     */
    public init(palette: color.Palette) {
        this.pix = []
        this.palette = palette
    }

    /**
     * 获取颜色模型
     *
     * @return Type of color.Model
     */
    public func colorModel(): color.Model {
        return palette
    }

    /**
     * 获取图片尺寸边界
     *
     * @return Type of Rectangle
     */
    public func bounds(): Rectangle {
        rect
    }

    /**
     * 获取某坐标像素颜色
     *
     * @param x of Int64
     * @param y of Int64
     *
     * @return Type of color.Color
     */
    public func at(x: Int64, y: Int64): color.Color {
        if (palette.buf.size == 0) {
            return nilColor
        }
        if (!Point(x, y).isIn(rect)) {
            return palette.buf[0]
        }
        let i = pixOffset(x, y)
        palette.buf[Int64(pix[i])]
    }

    /**
     * 获取某坐标像素64位RGBA颜色
     *
     * @param x of Int64
     * @param y of Int64
     *
     * @return Type of color.RGBA64C
     */
    public func rgba64At(x: Int64, y: Int64): color.RGBA64C {
        if (palette.buf.size == 0) {
            return color.RGBA64C()
        }
        let c: color.Color = if (Point(x, y).isIn(rect)) {
            let i = pixOffset(x, y)
            palette.buf[Int64(pix[i])]
        } else {
            palette.buf[0]
        }
        let (r, g, b, a) = c.rgba()
        color.RGBA64C(UInt16(r), UInt16(g), UInt16(b), UInt16(a))
    }

    /**
     * 获取某坐标像素信息起始位
     *
     * @param x of Int64
     * @param y of Int64
     *
     * @return Type of Int64
     */
    public func pixOffset(x: Int64, y: Int64): Int64 {
        (y - rect.min.y) * stride + (x - rect.min.x) * 1
    }

    /**
     * 设置某坐标像素颜色
     *
     * @param x of Int64
     * @param y of Int64
     * @param c of color.Color
     */
    @OverflowWrapping
    public func set(x: Int64, y: Int64, c: color.Color) {
        if (!Point(x, y).isIn(rect)) {
            return
        }
        let i = pixOffset(x, y)
        pix[i] = UInt8(palette.index(c))
    }

    /**
     * 设置某坐标像素64位RGBA颜色
     *
     * @param x of Int64
     * @param y of Int64
     * @param c of color.RGBA64C
     */
    @OverflowWrapping
    public func setRGBA64(x: Int64, y: Int64, c: color.RGBA64C) {
        if (!Point(x, y).isIn(rect)) {
            return
        }
        let i = pixOffset(x, y)
        pix[i] = UInt8(palette.index(c))
    }

    /**
     * 获取某坐标像素字节码
     *
     * @param x of Int64
     * @param y of Int64
     *
     * @return Type of UInt8
     */
    public func colorIndexAt(x: Int64, y: Int64): UInt8 {
        if (!Point(x, y).isIn(rect)) {
            return 0
        }
        let i = pixOffset(x, y)
        pix[i]
    }

    /**
     * 设置某坐标像素字节码
     *
     * @param x of Int64
     * @param y of Int64
     * @param index of UInt8
     */
    public func setColorIndex(x: Int64, y: Int64, index: UInt8) {
        if (!Point(x, y).isIn(rect)) {
            return
        }
        let i = pixOffset(x, y)
        pix[i] = index
    }

    /**
     * 获取某区域边界的图片
     *
     * @param r of Rectangle
     *
     * @return Type of Image
     */
    public func subImage(r: Rectangle): Image {
        var rect = r.intersect(rect)
        if (rect.empty()) {
            return Paletted(palette)
        }
        let i = pixOffset(rect.min.x, rect.min.y)
        Paletted(pix[i..pix.size], stride, this.rect.intersect(rect), palette)
    }

    /**
     * 是否不透明
     *
     * @return Type of Bool
     */
    public func opaque(): Bool {
        let present = Array<Bool>(256, {_=>false})
        var i0 = 0
        var i1 = rect.dx()
        for (y in rect.min.y..rect.max.y) {
            for (c in pix[i0..i1]) {
                present[Int64(c)] = true
            }
            i0 += stride
            i1 += stride
        }
        for (i in 0..palette.buf.size) {
            let c = palette.buf[i]
            if (!present[i]) {
                continue
            }
            let (_, _, _, a) = c.rgba()
            if (a != 0xffff) {
                return false
            }
        }
        return true
    }

    /**
     * The Function is hashCode
     *
     * @return Type of Int64
     */
    public func hashCode(): Int64 {
        var dfh: DefaultHasher = DefaultHasher()
        dfh.write("name=")
        dfh.write("Paletted")
        dfh.write(pix.size.hashCode())
        dfh.write(stride.hashCode())
        dfh.write(rect.hashCode())
        return dfh.finish()
    }

    /**
     * The Function is eq
     *
     * @param i of Image
     *
     * @return Type of Bool
     */
    public func eq(i: Image): Bool {
        return this.hashCode() == i.hashCode()
    }
}
