/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * GIF格式模块
 */

package image4cj.gif

import std.io.*
import std.fs.*
import std.collection.*
import image4cj.internals.imageutil.*
import image4cj.internals.model.*
import image4cj.color.*
import image4cj.image.*
import image4cj.gif.lzw.*

/*
 * The class is TooMuchException inherited from Exception
 * @author changeden
 */
class TooMuchException <: Exception {
    /*
     * The Function is init constructor
     *
     */
    init() {
        super("gif: too much image data")
    }
}

// Masks Fields.
/* let member fColorTable type is UInt8 */
let fColorTable: UInt8 = 1 << 7

/* let member fInterlace type is UInt8 */
let fInterlace: UInt8 = 1 << 6

/* let member fColorTableBitsMask type is UInt8 */
let fColorTableBitsMask: UInt8 = 7

// Masks Graphic control flags.
/* let member gcTransparentColorSet type is UInt8 */
let gcTransparentColorSet: UInt8 = 1

/* let member gcDisposalMethodMask type is UInt8 */
let gcDisposalMethodMask: UInt8 = 7 << 2

// Disposal Methods.
/** let member DisposalNone */
public let DisposalNone = 0x01

/** let member DisposalBackground */
public let DisposalBackground = 0x02

/** let member DisposalPrevious */
public let DisposalPrevious = 0x03

// Section indicators.
/* let member sExtension type is UInt8 */
let sExtension: UInt8 = 0x21

/* let member sImageDescriptor type is UInt8 */
let sImageDescriptor: UInt8 = 0x2C

/* let member sTrailer type is UInt8 */
let sTrailer: UInt8 = 0x3B

// Extensions.
/* let member eText type is UInt8 */
let eText: UInt8 = 0x01 // Plain Text

/* let member eGraphicControl type is UInt8 */
let eGraphicControl: UInt8 = 0xF9 // Graphic Control

/* let member eComment type is UInt8 */
let eComment: UInt8 = 0xFE // Comment

/* let member eApplication type is UInt8 */
let eApplication: UInt8 = 0xFF // Application

/*
 * The Function is readFull
 *
 * @param r of InputStream
 * @param b of Array<UInt8>
 *
 * @return Type of ?Exception
 */
func readFull(r: InputStream, b: Array<UInt8>): ?Exception {
    let min = b.size
    var n = 0

    /* var member err type is ?Exception */
    var err: ?Exception = None
    while (n < min) {
        try {
            let buf = b[n..min]
            let nn = r.read(buf)
            if (nn == 0) {
                err = EOF()
                break
            }
            n += nn
        } catch (e: Exception) {
            err = e
            break
        }
    }
    if (n >= min) {
        err = None
    } else if (n > 0 && if (let Some(e) <- err) {
        if (e is EOF) {
            true
        } else {
            false
        }
    } else {
        false
    }) {
        err = ErrUnexpectedEOF()
    }
    err
}

/*
 * The Function is readByte
 *
 * @param r of InputStream
 *
 * @return Type of (UInt8, ?Exception)
 */
func readByte(r: InputStream): (UInt8, ?Exception) {
    let b = Array<UInt8>(1, {_=>0})
    let e = readFull(r, b)
    (b[0], e)
}

/*
 * The class is InterlaceScan
 * @author changeden
 */
class InterlaceScan {
    /* let member skip type is Int64 */
    let skip: Int64

    /* let member start type is Int64 */
    let start: Int64

    /*
     * The Function is init constructor
     *
     * @param skip of Int64
     * @param start of Int64
     */
    init(skip: Int64, start: Int64) {
        this.skip = skip
        this.start = start
    }
}

/* let member interlacing */
let interlacing = [
    InterlaceScan(8, 0),
    InterlaceScan(8, 4),
    InterlaceScan(4, 2),
    InterlaceScan(2, 1)
]

/*
 * The class is Decoder
 * @author changeden
 */
class Decoder {
    /* var member r type is InputStream */
    var r: InputStream = ByteBuffer()

    /* var member vers type is String */
    var vers: String = ""

    /* var member width type is Int64 */
    var width: Int64 = 0

    /* var member height type is Int64 */
    var height: Int64 = 0

    /* var member loopCount type is Int64 */
    var loopCount: Int64 = 0

    /* var member delayTime type is Int64 */
    var delayTime: Int64 = 0

    /* var member backgroundIndex type is UInt8 */
    var backgroundIndex: UInt8 = 0

    /* var member disposalMethod type is UInt8 */
    var disposalMethod: UInt8 = 0

    /* var member imageFields type is UInt8 */
    var imageFields: UInt8 = 0

    /* var member transparentIndex type is UInt8 */
    var transparentIndex: UInt8 = 0

    /* var member hasTransparentIndex type is Bool */
    var hasTransparentIndex: Bool = false

    /* var member globalColorTable type is ?Palette */
    var globalColorTable: ?Palette = None

    /* var member delay type is ArrayList<Int64> */
    var delay: ArrayList<Int64> = ArrayList<Int64>()

    /* var member disposal type is ArrayList<UInt8> */
    var disposal: ArrayList<UInt8> = ArrayList<UInt8>()

    /* var member image type is ArrayList<Paletted> */
    var image: ArrayList<Paletted> = ArrayList<Paletted>()

    /* let member tmp type is Array<UInt8> */
    let tmp: Array<UInt8> = Array<UInt8>(1024, {_=>0})

    /*
     * The Function is init constructor
     *
     */
    init() {}

    /*
     * The Function is decode
     *
     * @param r of InputStream 输入流
     * @param configOnly of Bool 是否仅获取配置信息
     * @param keepAllFrames of Bool 是否获取所有帧
     */
    func decode(r: BufferedInputStream<InputStream>, configOnly: Bool, keepAllFrames: Bool) {
        this.r = r
        this.loopCount = -1
        readHeaderAndScreenDescriptor()
        if (configOnly) {
            return
        }
        while (true) {
            let (c, nerr) = readByte(this.r)
            if (let Some(e) <- nerr) {
                throw Exception("gif: reading frames: ${e}")
            }
            if (c == sExtension) {
                readExtension()
            } else if (c == sImageDescriptor) {
                readImageDescriptor(keepAllFrames)
            } else if (c == sTrailer) {
                if (this.image.size == 0) {
                    throw Exception("gif: missing image data")
                }
                return
            } else {
                throw Exception("gif: unknown block type: ${c}")
            }
        }
    }

    /*
     * The Function is readToTemp
     *
     * @param l of Int64
     *
     * @return Type of ?Exception
     */
    func readToTemp(l: Int64): ?Exception {
        readFull(this.r, this.tmp[0..l])
    }

    /*
     * The Function is readHeaderAndScreenDescriptor
     *
     */
    func readHeaderAndScreenDescriptor() {
        if (let Some(e) <- readToTemp(13)) {
            throw Exception("gif: reading header: ${e}")
        }
        this.vers = String.fromUtf8(this.tmp[0..6])
        if (!("GIF87a" == this.vers || "GIF89a" == this.vers)) {
            throw Exception("gif: can't recognize format ${this.vers}")
        }
        this.width = Int64(this.tmp[6]) + (Int64(this.tmp[7]) << 8)
        this.height = Int64(this.tmp[8]) + (Int64(this.tmp[9]) << 8)
        let fields = this.tmp[10]
        if ((fields & fColorTable) != 0) {
            this.backgroundIndex = this.tmp[11]
            this.globalColorTable = readColorTable(fields)
        }
    }

    /*
     * The Function is readColorTable
     *
     * @param fields of UInt8
     *
     * @return Type of Palette
     */
    func readColorTable(fields: UInt8): Palette {
        let n = Int64(1) << (1 + UInt32(fields & fColorTableBitsMask))
        if (let Some(e) <- readToTemp(3 * n)) {
            throw Exception("gif: reading color table: ${e}")
        }
        var j = 0
        var p = Palette(n)
        for (i in 0..p.size()) {
            p[i] = RGBAC(this.tmp[j + 0], this.tmp[j + 1], this.tmp[j + 2], 0xFF)
            j += 3
        }
        p
    }

    /*
     * The Function is readExtension
     *
     */
    func readExtension() {
        let (extension, err) = readByte(this.r)
        if (let Some(e) <- err) {
            throw Exception("gif: reading extension: ${e}")
        }
        var size = 0
        if (extension == eText) {
            size = 13
        } else if (extension == eGraphicControl) {
            return readGraphicControl()
        } else if (extension == eComment) {}
        else if (extension == eApplication) {
            let (b, merr) = readByte(this.r)
            if (let Some(e) <- merr) {
                throw Exception("gif: reading extension: ${e}")
            } else {
                size = Int64(b)
            }
        } else {
            throw Exception("gif: unknown extension ${extension}")
        }
        if (size > 0) {
            if (let Some(e) <- readToTemp(size)) {
                throw Exception("gif: reading extension: ${e}")
            }
        }
        var n = 0
        if (extension == eApplication && "NETSCAPE2.0".toArray() == this.tmp[0..size]) {
            let (mn, merr) = readBlock()
            n = mn
            if (let Some(e) <- merr) {
                throw Exception("gif: reading extension: ${e}")
            }
            if (n == 0) {
                return
            }
            if (n == 3 && this.tmp[0] == 1) {
                this.loopCount = Int64(this.tmp[1]) | (Int64(this.tmp[2]) << 8)
            }
        }
        while (true) {
            let (mn, merr) = readBlock()
            n = mn
            if (let Some(e) <- merr) {
                throw Exception("gif: reading extension: ${e}")
            }
            if (n == 0) {
                return
            }
        }
    }

    /*
     * The Function is readBlock
     *
     * @return Type of (Int64, ?Exception)
     */
    func readBlock(): (Int64, ?Exception) {
        let (n, err) = readByte(this.r)
        if (n == 0 || if (let Some(_) <- err) {
            true
        } else {
            false
        }) {
            return (0, err)
        }
        if (let Some(e) <- readToTemp(Int64(n))) {
            (0, Exception("gif: reading extension: ${e}"))
        } else {
            (Int64(n), None)
        }
    }

    /*
     * The Function is readGraphicControl
     *
     */
    func readGraphicControl() {
        if (let Some(e) <- readToTemp(6)) {
            throw Exception("gif: can't read graphic control: ${e}")
        }
        if (this.tmp[0] != 4) {
            throw Exception("gif: invalid graphic control extension block size: ${this.tmp[0]}")
        }
        let flags = this.tmp[1]
        this.disposalMethod = (flags & gcDisposalMethodMask) >> 2
        this.delayTime = Int64(this.tmp[2]) | (Int64(this.tmp[3]) << 8)
        if ((flags & gcTransparentColorSet) != 0) {
            this.transparentIndex = this.tmp[4]
            this.hasTransparentIndex = true
        }
        if (this.tmp[5] != 0) {
            throw Exception("gif: invalid graphic control extension block terminator: ${this.tmp[5]}")
        }
    }

    /*
     * The Function is readImageDescriptor
     *
     * @param keepAllFrames of Bool
     */
    func readImageDescriptor(keepAllFrames: Bool) {
        let m = imageFromDescriptor()
        let useLocalColorTable = (this.imageFields & fColorTable) != 0
        if (useLocalColorTable) {
            m.palette = readColorTable(this.imageFields)
        } else {
            if (let None <- this.globalColorTable) {
                throw Exception("gif: no color table")
            }
            m.palette = this.globalColorTable ?? Palette()
        }
        if (this.hasTransparentIndex) {
            if (!useLocalColorTable) {
                m.palette = if (let Some(l) <- this.globalColorTable) {
                    Palette(l.buf.toArray())
                } else {
                    Palette()
                }
            }
            let ti = Int64(this.transparentIndex)
            if (ti < m.palette.size()) {
                m.palette[ti] = RGBAC()
            } else {
                let p = Palette(ti + 1)
                copy(p.buf, m.palette.buf)
                for (i in m.palette.size()..p.size()) {
                    p[i] = RGBAC()
                }
                m.palette = p
            }
        }
        let (litWidth, err) = readByte(this.r)
        if (let Some(e) <- err) {
            throw Exception("gif: reading image data: ${e}")
        }
        if (litWidth < 2 || litWidth > 8) {
            throw Exception("gif: pixel size in decode out of range: ${litWidth}")
        }
        let br = BlockReader(this)
        let lzwr = Reader(br, Order.LSB, Int64(litWidth))
        try {
            var buf = m.pix.toArray()
            if (let Some(e) <- readFull(lzwr, buf)) {
                if (!(err is ErrUnexpectedEOF)) {
                    throw Exception("gif: reading image data: ${e}")
                }
                throw Exception("gif: not enough image data")
            }
            copy(m.pix, buf)
            try {
                buf = [0]
                let n = lzwr.read(buf)
                if (n != 0) {
                    throw TooMuchException()
                }
            } catch (e: EOF) {} catch (e: ErrUnexpectedEOF) {}
            br.close()
            if (m.palette.size() < 256) {
                for (pixel in m.pix) {
                    if (Int64(pixel) >= m.palette.size()) {
                        throw Exception("gif: invalid pixel value")
                    }
                }
            }
            if ((this.imageFields & fInterlace) != 0) {
                uninterlace(m)
            }
            if (keepAllFrames || this.image.size == 0) {
                this.image.add(m)
                this.delay.add(this.delayTime)
                this.disposal.add(this.disposalMethod)
            }
            this.delayTime = 0
            this.hasTransparentIndex = false
        } catch (e: TooMuchException) {
            throw e
        } catch (e: EOF) {} catch (e: ErrUnexpectedEOF) {} catch (e: Exception) {
            throw Exception("gif: reading image data: ${e}")
        } finally {
            lzwr.close()
        }
    }

    /*
     * The Function is imageFromDescriptor
     *
     * @return Type of Paletted
     */
    func imageFromDescriptor(): Paletted {
        if (let Some(e) <- readToTemp(9)) {
            throw Exception("gif: can't read image descriptor: ${e}")
        }
        let left = Int64(this.tmp[0]) + (Int64(this.tmp[1]) << 8)
        let top = Int64(this.tmp[2]) + (Int64(this.tmp[3]) << 8)
        let width = Int64(this.tmp[4]) + (Int64(this.tmp[5]) << 8)
        let height = Int64(this.tmp[6]) + (Int64(this.tmp[7]) << 8)
        this.imageFields = this.tmp[8]
        if (left + width > this.width || top + height > this.height) {
            throw Exception("gif: frame bounds larger than image bounds")
        }
        let rect = Rectangle(Point(left, top), Point(left + width, top + height))
        Paletted(rect, Palette())
    }

    /*
     * The Function is uninterlace
     *
     * @param m of Paletted
     */
    func uninterlace(m: Paletted) {
        let dx = m.bounds().dx()
        let dy = m.bounds().dy()
        let nPix = Array<UInt8>(dx * dy, {_=>0})
        var offset = 0
        for (pass in interlacing) {
            var nOffset = pass.start * dx
            for (_ in pass.start..dy : pass.skip) {
                copy(nPix, m.pix, dstStart: nOffset, dstEnd: nOffset + dx, srcStart: offset, srcEnd: offset + dx)
                offset += dx
                nOffset += dx * pass.skip
            }
        }
        m.pix = nPix
    }
}

/*
 * The class is BlockReader inherited from InputStream
 * @author changeden
 */
class BlockReader <: InputStream {
    /* var member d type is Decoder */
    var d: Decoder

    /* var member i type is UInt8 */
    var i: UInt8 = 0

    /* var member j type is UInt8 */
    var j: UInt8 = 0
    var err: ?Exception = None

    /*
     * The Function is init constructor
     *
     * @param d of Decoder
     */
    init(d: Decoder) {
        this.d = d
    }

    /*
     * The Function is fill
     *
     */
    func fill() {
        if (let Some(_) <- this.err) {
            return
        }
        let (mj, merr) = readByte(this.d.r)
        this.j = mj
        this.err = merr
        if (mj == 0 && if (let Some(_) <- merr) {
            false
        } else {
            true
        }) {
            this.err = EOF()
            return
        }
        if (let Some(_) <- this.err) {
            return
        }
        this.i = 0
        let t = this.d.tmp[0..Int64(mj)]
        this.err = readFull(this.d.r, t)
        if (let Some(_) <- this.err) {
            this.j = 0
        }
    }

    /**
     * The Function is readByte
     *
     * @return Type of (UInt8, ?Exception)
     */
    public func readByte(): (UInt8, ?Exception) {
        if (this.i == this.j) {
            fill()
            if (let Some(e) <- this.err) {
                return (0, e)
            }
        }
        let c = this.d.tmp[Int64(this.i)]
        this.i++
        (c, None)
    }

    /**
     * The Function is read
     *
     * @param p of Array<UInt8>
     *
     * @return Type of (Int64)
     */
    public func read(p: Array<UInt8>): (Int64) {
        if (p.size == 0 || if (let Some(_) <- this.err) {
            true
        } else {
            false
        }) {
            throw this.err ?? Exception()
        }
        if (this.i == this.j) {
            fill()
            if (let Some(e) <- this.err) {
                throw e
            }
        }
        let n = copy(p, this.d.tmp, srcStart: Int64(this.i), srcEnd: Int64(this.j))
        this.i += UInt8(n)
        n
    }

    /*
     * The Function is close
     *
     */
    func close() {
        if (let Some(e) <- this.err) {
            if (e is EOF) {
                return
            }
            throw e
        }
        if (this.i == this.j) {
            fill()
            if (let Some(e) <- this.err) {
                if (e is EOF) {
                    return
                }
                throw e
            } else {
                if (this.j > 1) {
                    throw TooMuchException()
                }
            }
        }
        fill()
        if (let Some(e) <- this.err) {
            if (e is EOF) {
                return
            }
            throw e
        }
        throw TooMuchException()
    }
}

/**
 * 解码GIF图片
 *
 * @param r of BufferedInputStream 输入流
 *
 * @return Type of Image
 */
public func decode(r: BufferedInputStream<InputStream>): Image {
    let d = Decoder()
    d.decode(r, false, false)
    d.image[0]
}

/**
 * 解码GIF图片
 *
 * @param r of File 文件流
 *
 * @return Type of Image
 */
public func decode(r: File): Image {
    let bs = BufferedInputStream<InputStream>(r)
    decode(bs)
}

/**
 * The class is Gif
 * @author changeden
 */
public class GifInfo {
    /** var member image type is Array<Paletted> */
    public var image: Array<Paletted> = []

    /** var member delay type is Array<Int64> */
    public var delay: Array<Int64> = []

    /** var member loopCount type is Int64 */
    public var loopCount: Int64 = 0

    /** var member disposal type is ?Array<UInt8> */
    public var disposal: ?Array<UInt8> = None

    /** var member config type is Config */
    public var config: Config = Config()

    /** var member backgroundIndex type is UInt8 */
    public var backgroundIndex: UInt8 = 0

    public init() {}

    public init(
        image: Array<Paletted>,
        delay: Array<Int64>,
        loopCount: Int64,
        disposal: ?Array<UInt8>,
        config: Config,
        backgroundIndex: UInt8
    ) {
        this.image = image
        this.delay = delay
        this.loopCount = loopCount
        this.disposal = disposal
        this.config = config
        this.backgroundIndex = backgroundIndex
    }
}

/**
 * 解码GIF图片所有帧
 *
 * @param r of BufferedInputStream 输入流
 *
 * @return Type of Gif
 */
public func decodeAll(r: BufferedInputStream<InputStream>): GifInfo {
    let d = Decoder()
    d.decode(r, false, true)
    GifInfo(
        d.image.toArray(),
        d.delay.toArray(),
        d.loopCount,
        d.disposal.toArray(),
        Config(d.globalColorTable.getOrThrow(), d.width, d.height),
        d.backgroundIndex
    )
}

/**
 * 解码GIF图片所有帧
 *
 * @param r of File 文件流（输入）
 *
 * @return Type of Gif
 */
public func decodeAll(r: File): GifInfo {
    let bs = BufferedInputStream<InputStream>(r)
    decodeAll(bs)
}

/**
 * 解码GIF信息
 *
 * @param r of BufferedInputStream 输入流
 *
 * @return Type of Config
 */
public func decodeConfig(r: BufferedInputStream<InputStream>): Config {
    let d = Decoder()
    d.decode(r, true, false)
    Config(d.globalColorTable.getOrThrow(), d.width, d.height)
}

/**
 * 解码GIF信息
 *
 * @param r of File 文件流（输入）
 *
 * @return Type of Config
 */
public func decodeConfig(r: File): Config {
    let bs = BufferedInputStream<InputStream>(r)
    decodeConfig(bs)
}

/**
 * GIF格式模块注册器
 *
 * @return Type of Unit
 */
public func register(): Unit {
    registerFormat("gif", "GIF8?a", decode, decodeConfig)
}
