/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * LZW压缩算法
 */

package image4cj.gif.lzw

import std.io.*
import image4cj.internals.imageutil.*

public enum Order <: Hashable {
    LSB | MSB

    /**
     * The Function is hashCode
     *
     * @return Type of Int64
     */
    public func hashCode(): Int64 {
        match (this) {
            case LSB => 0
            case MSB => 1
        }
    }

    /**
     * The Function is ==
     *
     * @param r of Order
     *
     * @return Type of Bool
     */
    public operator func ==(r: Order): Bool {
        this.hashCode() == r.hashCode()
    }

    /**
     * The Function is !=
     *
     * @param r of Order
     *
     * @return Type of Bool
     */
    public operator func !=(r: Order): Bool {
        this.hashCode() != r.hashCode()
    }
}

/*
 * The class is ClosedException inherited from Exception
 * @author changeden
 */
class ClosedException <: Exception {
    /*
     * The Function is init constructor
     *
     */
    init() {
        super("lzw: reader/writer is closed")
    }
}

/* let member maxWidth type is UInt32 */
let maxWidth: UInt32 = 12

/* let member decoderInvalidCode type is UInt16 */
let decoderInvalidCode: UInt16 = 0xffff

/* let member flushBuffer */
let flushBuffer = 1 << maxWidth

/**
 * The class is Reader inherited from InputStream
 * @author changeden
 */
public class Reader <: InputStream {
    /* var member r type is InputStream */
    var r: InputStream = ByteBuffer()

    /* var member bits type is UInt32 */
    var bits: UInt32 = 0

    /* var member nBits type is UInt32 */
    var nBits: UInt32 = 0

    /* var member width type is UInt32 */
    var width: UInt32 = 0

    /* var member readFunc type is ?(Reader) -> (UInt16, ?Exception) */
    var readFunc: ?(Reader) -> (UInt16, ?Exception) = None

    /* var member litWidth type is Int64 */
    var litWidth: Int64 = 0

    /* var member err type is ?Exception */
    var err: ?Exception = None

    /* var member clear type is UInt16 */
    var clear: UInt16 = 0

    /* var member eof type is UInt16 */
    var eof: UInt16 = 0

    /* var member hi type is UInt16 */
    var hi: UInt16 = 0

    /* var member overflow type is UInt16 */
    var overflow: UInt16 = 0

    /* var member last type is UInt16 */
    var last: UInt16 = 0

    /* let member suffix type is Array<UInt8> */
    let suffix: Array<UInt8> = Array<UInt8>(1 << maxWidth, {_ => 0})

    /* let member prefix type is Array<UInt16> */
    let prefix: Array<UInt16> = Array<UInt16>(1 << maxWidth, {_ => 0})

    /* let member output type is Array<UInt8> */
    let output: Array<UInt8> = Array<UInt8>(2 * (1 << maxWidth), {_ => 0})

    /* var member o type is Int64 */
    var o: Int64 = 0

    /* var member toRead type is Array<UInt8> */
    var toRead: Array<UInt8> = []

    /**
     * The Function is init constructor
     *
     * @param r of InputStream
     * @param order of Order
     * @param litWidth of Int64
     */
    public init(r: InputStream, order: Order, litWidth: Int64) {
        initiator(r, order, litWidth)
    }

    /*
     * The Function is initiator
     *
     * @param src of InputStream
     * @param order of Order
     * @param litWidth of Int64
     */
    func initiator(src: InputStream, _: Order, litWidth: Int64) {
        this.readFunc = {r => r.readLSB()}
        if (litWidth < 2 || 8 < litWidth) {
            this.err = Exception("lzw: litWidth ${litWidth} out of range")
            return
        }
        this.r = src
        this.litWidth = litWidth
        this.width = 1 + UInt32(litWidth)
        this.clear = UInt16(1) << UInt32(litWidth)
        this.eof = this.clear + 1
        this.hi = this.clear + 1
        this.overflow = UInt16(1) << this.width
        this.last = decoderInvalidCode
    }

    /*
     * The Function is readByte
     *
     * @return Type of (UInt8, ?Exception)
     */
    func readByte(): (UInt8, ?Exception) {
        let b = Array<UInt8>(1, {_ => 0})
        let n = this.r.read(b)
        if (n == 0) {
            (0, EOF())
        } else {
            (b[0], None)
        }
    }

    /*
     * The Function is readLSB
     *
     * @return Type of (UInt16, ?Exception)
     */
    func readLSB(): (UInt16, ?Exception) {
        while (this.nBits < this.width) {
            let (x, merr) = readByte()
            if (let Some(e) <- merr) {
                return (0, e)
            }
            this.bits |= UInt32(x) << this.nBits
            this.nBits += 8
        }
        let code = UInt16(this.bits & ((1 << this.width) - 1))
        this.bits >>= this.width
        this.nBits -= this.width
        (code, None)
    }

    /**
     * The Function is read
     *
     * @param b of Array<Byte>
     *
     * @return Type of Int64
     */
    public func read(b: Array<Byte>): Int64 {
        while (true) {
            if (this.toRead.size > 0) {
                let n = copy(b, this.toRead)
                this.toRead = if (n < this.toRead.size) {
                    this.toRead[n..this.toRead.size]
                } else {
                    []
                }
                return n
            }
            if (let Some(e) <- this.err) {
                throw e
            } else {
                decode()
            }
        }
        0
    }

    /*
     * The Function is decode
     *
     */
    func decode() {
        while (true) {
            let (code, merr) = this.readFunc.getOrThrow()(this)
            if (let Some(e) <- merr) {
                this.err = if (e is EOF) {
                    ErrUnexpectedEOF()
                } else {
                    e
                }
                break
            }
            if (code < this.clear) {
                this.output[this.o] = UInt8(code)
                this.o++
                if (this.last != decoderInvalidCode) {
                    // Save what the hi code expands to.
                    this.suffix[Int64(this.hi)] = UInt8(code)
                    this.prefix[Int64(this.hi)] = this.last
                }
            } else if (code == this.clear) {
                this.width = 1 + UInt32(this.litWidth)
                this.hi = this.eof
                this.overflow = 1 << this.width
                this.last = decoderInvalidCode
                continue
            } else if (code == this.eof) {
                this.err = EOF()
                break
            } else if (code <= this.hi) {
                var c = code
                var i = this.output.size - 1
                if (code == this.hi && this.last != decoderInvalidCode) {
                    c = this.last
                    while (c >= this.clear) {
                        c = this.prefix[Int64(c)]
                    }
                    this.output[i] = UInt8(c)
                    i--
                    c = this.last
                }
                while (c >= this.clear) {
                    this.output[i] = this.suffix[Int64(c)]
                    i--
                    c = this.prefix[Int64(c)]
                }
                this.output[i] = UInt8(c)
                this.o += copy(this.output[this.o..this.output.size], this.output[i..this.output.size])
                if (this.last != decoderInvalidCode) {
                    this.suffix[Int64(this.hi)] = UInt8(c)
                    this.prefix[Int64(this.hi)] = this.last
                }
            } else {
                this.err = Exception("lzw: invalid code")
                break
            }
            this.last = code
            this.hi++
            if (this.hi >= this.overflow) {
                if (this.hi > this.overflow) {
                    throw Exception("unreachable")
                }
                if (this.width == maxWidth) {
                    this.last = decoderInvalidCode
                    this.hi--
                } else {
                    this.width++
                    this.overflow = 1 << this.width
                }
            }
            if (this.o >= flushBuffer) {
                break
            }
        }
        this.toRead = if (this.o > 0) {
            this.output[0..this.o]
        } else {
            []
        }
        this.o = 0
    }

    /**
     * The Function is close
     *
     */
    public func close() {
        this.err = ClosedException()
    }
}
