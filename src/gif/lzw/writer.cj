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

/* let member maxCode type is UInt32 */
let maxCode: UInt32 = (1 << 12) - 1

/* let member invalidCode type is UInt32 */
let invalidCode: UInt32 = UInt32((1 << 32) - 1)

/* let member tableSize */
let tableSize = 4 * (1 << 12)

/* let member tableMask type is UInt32 */
let tableMask: UInt32 = UInt32(tableSize - 1)

/* let member invalidEntry type is UInt32 */
let invalidEntry: UInt32 = 0

/*
 * The class is OutOfCodesException inherited from Exception
 * @author changeden
 */
class OutOfCodesException <: Exception {
    /*
     * The Function is init constructor
     *
     */
    init() {
        super("lzw: out of codes")
    }
}

/**
 * The class is Writer
 * @author changeden
 */
public class Writer {
    /* var member w type is OutputStream */
    var w: OutputStream = ByteBuffer()

    /* var member order type is Order */
    var order: Order = LSB

    /* var member writeFunc type is ?(Writer, UInt32) -> ?Exception */
    var writeFunc: ?(Writer, UInt32) -> ?Exception = None

    /* var member bits type is UInt32 */
    var bits: UInt32 = 0

    /* var member nBits type is UInt32 */
    var nBits: UInt32 = 0

    /* var member width type is UInt32 */
    var width: UInt32 = 0

    /* var member litWidth type is UInt32 */
    var litWidth: UInt32 = 0

    /* var member hi type is UInt32 */
    var hi: UInt32 = 0

    /* var member overflow type is UInt32 */
    var overflow: UInt32 = 0

    /* var member savedCode type is UInt32 */
    var savedCode: UInt32 = 0

    /* var member err type is ?Exception */
    var err: ?Exception = None

    /* let member table type is Array<UInt32> */
    let table: Array<UInt32> = Array<UInt32>(tableSize, {_ => 0})

    /**
     * The Function is init constructor
     *
     * @param dst of OutputStream
     * @param order of Order
     * @param litWidth of Int64
     */
    public init(dst: OutputStream, order: Order, litWidth: Int64) {
        initiator(dst, order, litWidth)
    }

    /*
     * The Function is initiator
     *
     * @param dst of OutputStream
     * @param order of Order
     * @param litWidth of Int64
     */
    func initiator(dst: OutputStream, order: Order, litWidth: Int64) {
        this.writeFunc = {r, c => r.writeLSB(c)}
        if (litWidth < 2 || 8 < litWidth) {
            this.err = Exception("lzw: litWidth ${litWidth} out of range")
            return
        }
        this.w = dst
        let lw = UInt32(litWidth)
        this.order = order
        this.width = 1 + lw
        this.litWidth = lw
        this.hi = (1 << lw) + 1
        this.overflow = 1 << (lw + 1)
        this.savedCode = invalidCode
    }

    /*
     * The Function is writeLSB
     *
     * @param c of UInt32
     *
     * @return Type of ?Exception
     */
    @OverflowWrapping
    func writeLSB(c: UInt32): ?Exception {
        this.bits |= c << this.nBits
        this.nBits += this.width
        while (this.nBits >= 8) {
            try {
                this.w.write([UInt8(this.bits)])
            } catch (e: Exception) {
                return e
            }
            this.bits >>= 8
            this.nBits -= 8
        }
        None
    }

    /*
     * The Function is incHi
     *
     * @return Type of ?Exception
     */
    func incHi(): ?Exception {
        this.hi++
        if (this.hi == this.overflow) {
            this.width++
            this.overflow <<= 1
        }
        if (this.hi == maxCode) {
            let clear = UInt32(1) << this.litWidth
            try {
                this.writeFunc.getOrThrow()(this, clear)
            } catch (e: Exception) {
                return e
            }
            this.width = this.litWidth + 1
            this.hi = clear + 1
            this.overflow = clear << 1
            for (i in 0..this.table.size) {
                this.table[i] = invalidEntry
            }
            return OutOfCodesException()
        }
        None
    }

    /**
     * The Function is write
     *
     * @param np of Array<UInt8>
     *
     * @return Type of Int64
     */
    public func write(np: Array<UInt8>): Int64 {
        if (let Some(e) <- this.err) {
            throw e
        }
        let n = np.size
        if (n == 0) {
            return 0
        }
        let maxLit = UInt8((1 << this.litWidth) - 1)
        if (maxLit != 0xff) {
            for (x in np) {
                if (x > maxLit) {
                    let e = Exception("lzw: input byte too large for the litWidth")
                    this.err = e
                    throw e
                }
            }
        }
        var code = this.savedCode
        var p = np
        if (code == invalidCode) {
            let clear = UInt32(1) << this.litWidth
            if (let Some(e) <- this.writeFunc.getOrThrow()(this, clear)) {
                throw e
            } else {
                code = UInt32(p[0])
                p = p[1..p.size]
            }
        }

        /*
         * The Function is innerLoop
         *
         * @param key of UInt32
         * @param hash of UInt32
         *
         * @return Type of Bool
         */
        func innerLoop(key: UInt32, hash: UInt32): Bool {
            var h = hash
            var t = this.table[Int64(hash)]
            while (t != invalidEntry) {
                if (key == (t >> 12)) {
                    code = t & maxCode
                    return true
                }
                h = (h + 1) & tableMask
                t = this.table[Int64(h)]
            }
            false
        }
        var hash: UInt32 = 0
        for (x in p) {
            let literal = UInt32(x)
            let key = (code << 8) | literal
            hash = ((key >> 12) ^ key) & tableMask
            if (innerLoop(key, hash)) {
                continue
            }
            if (let Some(e) <- this.writeFunc.getOrThrow()(this, code)) {
                throw e
            }
            code = literal
            if (let Some(ne) <- incHi()) {
                if (ne is OutOfCodesException) {
                    continue
                }
                this.err = ne
                throw ne
            }
            while (true) {
                if (this.table[Int64(hash)] == invalidEntry) {
                    this.table[Int64(hash)] = (key << 12) | this.hi
                    break
                }
                hash = (hash + 1) & tableMask
            }
        }
        this.savedCode = code
        n
    }

    /**
     * The Function is close
     *
     */
    public func close() {
        if (let Some(e) <- this.err) {
            if (e is ClosedException) {
                return
            }
            throw e
        }
        this.err = ClosedException()
        if (this.savedCode != invalidCode) {
            if (let Some(e) <- this.writeFunc.getOrThrow()(this, this.savedCode)) {
                throw e
            }
            if (let Some(e) <- incHi()) {
                if (!(e is OutOfCodesException)) {
                    throw e
                }
            }
        } else {
            let clear = UInt32(1) << this.litWidth
            if (let Some(e) <- this.writeFunc.getOrThrow()(this, clear)) {
                throw e
            }
        }
        let eof = (UInt32(1) << this.litWidth) + 1
        if (let Some(e) <- this.writeFunc.getOrThrow()(this, eof)) {
            throw e
        }
        if (this.nBits > 0) {
            if (this.order == MSB) {
                this.bits >>= 24
            }
            this.w.write([UInt8(this.bits)])
        }
        this.w.flush()
    }
}
