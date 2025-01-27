/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * GIF格式模块
 */

package image4cj.gif

import std.io.*
import std.collection.*
import std.math.*
import image4cj.color.*
import image4cj.image.*
import image4cj.drawer.*
import image4cj.internals.model.*
import image4cj.internals.imageutil.*
import image4cj.color.palette.*
import image4cj.gif.lzw.*

/* let member gcLabel type is UInt8 */
let gcLabel: UInt8 = 0xF9

/* let member gcBlockSize type is UInt8 */
let gcBlockSize: UInt8 = 0x04

/* let member log2Lookup */
let log2Lookup = [2, 4, 8, 16, 32, 64, 128, 256]

/*
 * The Function is log2
 *
 * @param x of Int64
 *
 * @return Type of Int64
 */
func log2(x: Int64): Int64 {
    var i = 0
    for (v in log2Lookup) {
        if (x <= v) {
            return i
        }
        i++
    }
    -1
}

/*
 * The Function is writeUint16
 *
 * @param b of Array<UInt8>
 * @param u of UInt16
 */
@OverflowWrapping
func writeUint16(b: Array<UInt8>, u: UInt16) {
    b[0] = UInt8(u)
    b[1] = UInt8(u >> 8)
}

/*
 * The class is Encoder
 * @author changeden
 */
class Encoder {
    /* var member w type is OutputStream */
    var w: OutputStream = ByteBuffer()

    /* var member err type is ?Exception */
    var err: ?Exception = None

    /* var member g type is Gif */
    var g: GifInfo

    /* var member globalCT type is Int64 */
    var globalCT: Int64 = 0

    /* let member buf type is Array<UInt8> */
    let buf: Array<UInt8> = Array<UInt8>(256, {_=>0})

    /* let member globalColorTable type is Array<UInt8> */
    let globalColorTable: Array<UInt8> = Array<UInt8>(3 * 256, {_=>0})

    /* let member localColorTable type is Array<UInt8> */
    let localColorTable: Array<UInt8> = Array<UInt8>(3 * 256, {_=>0})

    /*
     * The Function is init constructor
     *
     * @param g of Gif
     */
    init(g: GifInfo) {
        this.g = g
    }

    /*
     * The Function is writeByte
     *
     * @param b of UInt8
     */
    func writeByte(b: UInt8) {
        write([b])
    }

    /*
     * The Function is write
     *
     * @param p of Array<UInt8>
     */
    func write(p: Array<UInt8>) {
        if (let Some(_) <- this.err) {
            return
        } else {
            try {
                this.w.write(p)
            } catch (e: Exception) {
                this.err = e
            }
        }
    }

    /*
     * The Function is flush
     *
     */
    func flush() {
        if (let Some(_) <- this.err) {
            return
        } else {
            try {
                this.w.flush()
            } catch (e: Exception) {
                this.err = e
            }
        }
    }

    /*
     * The Function is writeHeader
     *
     */
    func writeHeader() {
        if (let Some(_) <- this.err) {
            return
        }
        try {
            this.w.write([71, 73, 70, 56, 57, 97]) // GIF89a
        } catch (e: Exception) {
            this.err = e
            return
        }
        var tbuf = this.buf[0..2]
        writeUint16(tbuf, UInt16(this.g.config.width))
        tbuf = this.buf[2..4]
        writeUint16(tbuf, UInt16(this.g.config.height))
        write(this.buf[0..4])
        if (match (this.g.config.colorModel) {
            case Some(ccm) => match (ccm as Palette) {
                case Some(p) => if (p.size() > 0) {
                    let paddedSize = log2(p.size())
                    this.buf[0] = fColorTable | UInt8(paddedSize)
                    this.buf[1] = this.g.backgroundIndex
                    this.buf[2] = 0x00 // Pixel Aspect Ratio.
                    write(this.buf[0..3])
                    let (mglobalCT, merr) = encodeColorTable(this.globalColorTable, p, paddedSize)
                    this.globalCT = mglobalCT
                    match (merr) {
                        case Some(e) => match (this.err) {
                            case None =>
                                this.err = e
                                return
                            case _ => ()
                        }
                        case _ => ()
                    }
                    write(this.globalColorTable[0..this.globalCT])
                    false
                } else {
                    true
                }
                case _ => true
            }
            case _ => true
        }) {
            this.buf[0] = 0x00
            this.buf[1] = 0x00 // Background Color Index.
            this.buf[2] = 0x00 // Pixel Aspect Ratio.
            write(this.buf[0..3])
        }

        if (this.g.image.size > 1 && this.g.loopCount >= 0) {
            this.buf[0] = 0x21 // Extension Introducer.
            this.buf[1] = 0xff // Application Label.
            this.buf[2] = 0x0b // Block Size.
            write(this.buf[0..3])
            try {
                this.w.write([78, 69, 84, 83, 67, 65, 80, 69, 50, 46, 48]) // NETSCAPE2.0
            } catch (e: Exception) {
                if (let None <- this.err) {
                    this.err = e
                    return
                }
            }
            this.buf[0] = 0x03 // Block Size.
            this.buf[1] = 0x01 // Sub-block Index.
            tbuf = this.buf[2..4]
            writeUint16(tbuf, UInt16(this.g.loopCount))
            this.buf[4] = 0x00 // Block Terminator.
            write(this.buf[0..5])
        }
    }

    /*
     * The Function is colorTablesMatch
     *
     * @param localLen of Int64
     * @param transparentIndex of Int64
     *
     * @return Type of Bool
     */
    func colorTablesMatch(localLen: Int64, transparentIndex: Int64): Bool {
        let localSize = 3 * localLen
        if (transparentIndex >= 0) {
            let trOff = 3 * transparentIndex
            arrayEquals(this.globalColorTable[0..trOff], this.localColorTable[0..trOff]) && arrayEquals(
                this.globalColorTable[(trOff + 3)..localSize], this.localColorTable[(trOff + 3)..localSize])
        } else {
            arrayEquals(this.globalColorTable[0..localSize], this.localColorTable[0..localSize])
        }
    }

    /*
     * The Function is writeImageBlock
     *
     * @param pm of Paletted
     * @param delay of Int64
     * @param disposal of UInt8
     */
    func writeImageBlock(pm: Paletted, delay: Int64, disposal: UInt8) {
        if (let Some(_) <- this.err) {
            return
        }
        if (pm.palette.size() == 0) {
            this.err = Exception("gif: cannot encode image block with empty palette")
            return
        }
        let b = pm.bounds()
        if (b.min.x < 0 || b.max.x >= (1 << 16) || b.min.y < 0 || b.max.y >= (1 << 16)) {
            this.err = Exception("gif: image block is too large to encode")
            return
        }
        if (!b.isIn(Rectangle(Point(), Point(this.g.config.width, this.g.config.height)))) {
            this.err = Exception("gif: image block is out of bounds")
            return
        }
        var transparentIndex = -1
        var i = 0
        for (c in pm.palette.buf) {
            if (c is NilColor) {
                this.err = Exception("gif: cannot encode color table with nil entries")
                return
            }
            if (c.rgba()[3] == 0) {
                transparentIndex = i
                break
            }
            i++
        }

        if (delay > 0 || disposal != 0 || transparentIndex != -1) {
            this.buf[0] = sExtension // Extension Introducer.
            this.buf[1] = gcLabel // Graphic Control Label.
            this.buf[2] = gcBlockSize // Block Size.
            this.buf[3] = if (transparentIndex != -1) {
                0x01 | (disposal << 2)
            } else {
                0x00 | (disposal << 2)
            }
            var tbuf = this.buf[4..6]
            writeUint16(tbuf, UInt16(delay)) // Delay Time (1/100ths of a second)

            this.buf[6] = if (transparentIndex != -1) {
                UInt8(transparentIndex)
            } else {
                0x00
            }
            this.buf[7] = 0x00 // Block Terminator.
            write(this.buf[0..8])
        }
        this.buf[0] = sImageDescriptor
        var tbuf = this.buf[1..3]
        writeUint16(tbuf, UInt16(b.min.x))
        tbuf = this.buf[3..5]
        writeUint16(tbuf, UInt16(b.min.y))
        tbuf = this.buf[5..7]
        writeUint16(tbuf, UInt16(b.dx()))
        tbuf = this.buf[7..9]
        writeUint16(tbuf, UInt16(b.dy()))
        write(this.buf[0..9])

        let paddedSize = log2(pm.palette.size())
        if (match (this.g.config.colorModel) {
            case Some(ccm) => match (ccm as Palette) {
                case Some(gp) => if (pm.palette.size() <= gp.size() && gp[0].hashCode() == pm.palette[0].hashCode()) {
                    writeByte(0)
                    false
                } else {
                    true
                }
                case _ => true
            }
            case _ => true
        }) {
            let (ct, merr) = encodeColorTable(this.localColorTable, pm.palette, paddedSize)
            if (let Some(e) <- merr) {
                if (let None <- this.err) {
                    this.err = e
                }
                return
            }
            if (ct <= this.globalCT && colorTablesMatch(pm.palette.size(), transparentIndex)) {
                writeByte(0) // Use the global color table.
            } else {
                // Use a local color table.
                writeByte(fColorTable | UInt8(paddedSize))
                write(this.localColorTable[0..ct])
            }
        }

        let litWidth = max(paddedSize + 1, 2)
        writeByte(UInt8(litWidth)) // LZW Minimum Code Size.

        let bw = BlockWriter(this)
        bw.setup()
        let lzww = Writer(bw, Order.LSB, litWidth)
        let dx = b.dx()
        try {
            if (dx == pm.stride) {
                lzww.write(pm.pix[0..(dx * b.dy())].toArray())
            } else {
                var i = 0
                for (_ in b.min.y..b.max.y) {
                    lzww.write(pm.pix[i..(i + dx)].toArray())
                    i += pm.stride
                }
            }
        } catch (e: Exception) {
            this.err = e
            return
        } finally {
            lzww.close()
        }
        bw.close()
    }
}

/*
 * The Function is encodeColorTable
 *
 * @param dst of Array<UInt8>
 * @param p of Palette
 * @param size of Int64
 *
 * @return Type of (Int64, ?Exception)
 */
func encodeColorTable(dst: Array<UInt8>, p: Palette, size: Int64): (Int64, ?Exception) {
    if (size >= log2Lookup.size) {
        return (0, Exception("gif: cannot encode color table with more than 256 entries"))
    }
    var i = 0
    for (c in p.buf) {
        if (c is NilColor) {
            return (0, Exception("gif: cannot encode color table with nil entries"))
        }
        let (r, g, b) = if (let Some(rgba) <- (c as RGBAC)) {
            (rgba.r, rgba.g, rgba.b)
        } else {
            let (rr, gg, bb, _) = c.rgba()
            (UInt8(rr >> 8), UInt8(gg >> 8), UInt8(bb >> 8))
        }
        dst[3 * i + 0] = r
        dst[3 * i + 1] = g
        dst[3 * i + 2] = b
        i++
    }
    let n = log2Lookup[size]
    if (n > p.size()) {
        for (j in (3 * p.size())..(3 * n)) {
            dst[j] = 0
        }
    }
    (3 * n, None)
}

/*
 * The class is BlockWriter inherited from OutputStream
 * @author changeden
 */
class BlockWriter <: OutputStream {
    /* var member e type is Encoder */
    var e: Encoder

    /*
     * The Function is init constructor
     *
     * @param e of Encoder
     */
    init(e: Encoder) {
        this.e = e
    }

    /*
     * The Function is setup
     *
     */
    func setup() {
        this.e.buf[0] = 0
    }

    /**
     * The Function is flush
     *
     */
    public func flush() {
        if (let Some(er) <- this.e.err) {
            throw er
        }
    }

    /**
     * The Function is writeByte
     *
     * @param c of UInt8
     *
     * @return Type of ?Exception
     */
    public func writeByte(c: UInt8): ?Exception {
        if (let Some(er) <- this.e.err) {
            return er
        }
        this.e.buf[0] = this.e.buf[0] + 1
        this.e.buf[Int64(this.e.buf[0])] = c
        if (this.e.buf[0] < 255) {
            return None
        }
        this.e.write(this.e.buf[0..256])
        this.e.buf[0] = 0
        this.e.err
    }

    /**
     * The Function is write
     *
     * @param data of Array<UInt8>
     */
    public func write(data: Array<UInt8>) {
        for (c in data) {
            if (let Some(er) <- writeByte(c)) {
                throw er
            }
        }
    }

    /*
     * The Function is close
     *
     */
    func close() {
        if (this.e.buf[0] == 0) {
            this.e.writeByte(0)
        } else {
            let n = UInt32(this.e.buf[0])
            this.e.buf[Int64(n + 1)] = 0
            this.e.write(this.e.buf[0..Int64(n + 2)])
        }
        this.e.flush()
    }
}

/**
 * The class is Options
 * @author changeden
 */
public class Options {
    /** 颜色数 */
    public var numColors: Int64 = 0

    /** 量化器 */
    public var quantizer: ?Quantizer = None

    /** 画图处理器 */
    public var drawer: ?Drawer = None

    /**
     * The Function is init constructor
     *
     */
    public init() {}

    /**
     * The Function is init constructor
     *
     * @param numColors of Int64 颜色数
     */
    public init(numColors: Int64) {
        this(numColors, None, None)
    }

    /**
     * The Function is init constructor
     *
     * @param numColors of Int64 颜色数
     * @param quantizer of ?Quantizer 量化器
     * @param drawer of ?Drawer 画图处理器
     */
    public init(numColors: Int64, quantizer: ?Quantizer, drawer: ?Drawer) {
        this.numColors = numColors
        this.quantizer = quantizer
        this.drawer = drawer
    }
}

/**
 * 编码GIF图片所有帧
 *
 * @param w of OutputStream 输出流
 * @param g of Gif GIF图片信息
 */
public func encodeAll(w: OutputStream, g: GifInfo) {
    if (g.image.size == 0) {
        throw Exception("gif: must provide at least one image")
    }
    if (g.image.size != g.delay.size) {
        throw Exception("gif: mismatched image and delay lengths")
    }

    let e = Encoder(g)
    if (if (let Some(d) <- e.g.disposal) {
        if (e.g.image.size != d.size) {
            true
        } else {
            false
        }
    } else {
        false
    }) {
        throw Exception("gif: mismatched image and disposal lengths")
    }
    if (e.g.config == Config()) {
        let p = g.image[0].bounds().max
        e.g.config.width = p.x
        e.g.config.height = p.y
    } else {
        if (let Some(c) <- e.g.config.colorModel) {
            if (let None <- (c as Palette)) {
                throw Exception("gif: GIF color model must be a Palette")
            }
        }
    }

    e.w = if (w is BufferedOutputStream<OutputStream>) {
        w
    } else {
        BufferedOutputStream<OutputStream>(w)
    }

    e.writeHeader()
    var i = 0
    for (pm in g.image) {
        let disposal: UInt8 = if (let Some(d) <- g.disposal) {
            d[i]
        } else {
            0
        }
        e.writeImageBlock(pm, g.delay[i], disposal)
        i++
    }
    e.writeByte(sTrailer)
    e.flush()
    if (let Some(er) <- e.err) {
        throw er
    }
}

/**
 * 编码GIF图片某一帧
 *
 * @param w of OutputStream 输出流
 * @param m of Image 某一帧图片
 * @param o of ?Options 编码选项
 */
public func encode(w: OutputStream, m: Image, o: ?Options) {
    let b = m.bounds()
    if (b.dx() >= (1 << 16) || b.dy() >= (1 << 16)) {
        throw Exception("gif: image is too large to encode")
    }
    var opts = o ?? Options()
    if (opts.numColors < 1 || 256 < opts.numColors) {
        opts.numColors = 256
    }
    if (let None <- opts.drawer) {
        opts.drawer = FloydSteinberg
    }
    var pm: ?Paletted = match (m as Paletted) {
        case Some(p) => p
        case _ => match (m.colorModel() as Palette) {
            case Some(cp) =>
                let cpm = Paletted(b, cp)
                for (y in b.min.y..b.max.y) {
                    for (x in b.min.x..b.max.x) {
                        cpm.set(x, y, cp.convert(m.at(x, y)))
                    }
                }
                cpm

            case _ => None
        }
    }
    if (if (let Some(p) <- pm) {
        if (p.palette.size() > opts.numColors) {
            true
        } else {
            false
        }
    } else {
        true
    }) {
        pm = Paletted(b, Palette(plan9[0..opts.numColors]))
        if (let Some(q) <- opts.quantizer) {
            pm.getOrThrow().palette = q.quantize(Palette(opts.numColors), m)
        }
        opts.drawer.getOrThrow().drawer(pm.getOrThrow(), b, m, b.min)
    }

    if (let Some(p) <- pm) {
        if (p.rect.min != Point()) {
            let dup = p.rect.clone()
            p.rect = dup - dup.min
        }
        let gif = GifInfo([p], [0], 0, None, Config(p.palette, b.dx(), b.dy()), 0)
        encodeAll(w, gif)
    }
}
