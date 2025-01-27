package image4cj.drawer

import image4cj.internals.model.*
import image4cj.image.*
import image4cj.color.*
import std.objectpool.*

class KernelPoolBuffer {
    let buf: Array<Array<Float64>>

    init(buf: Array<Array<Float64>>) {
        this.buf = buf
    }
}

class KernelScaler <: Scaler {
    let kernel: Kernel
    let dw: Int64
    let dh: Int64
    let sw: Int64
    let sh: Int64
    let horizontal: Distrib
    let vertical: Distrib
    var pool: ?ObjectPool<KernelPoolBuffer> = None

    init(
        kernel!: Kernel,
        dw!: Int64,
        dh!: Int64,
        sw!: Int64,
        sh!: Int64,
        horizontal!: Distrib,
        vertical!: Distrib,
        usePool!: Bool
    ) {
        this.kernel = kernel
        this.dw = dw
        this.dh = dh
        this.sw = sw
        this.sh = sh
        this.horizontal = horizontal
        this.vertical = vertical
        if (usePool) {
            this.pool = ObjectPool<KernelPoolBuffer>(this.makeTmpBuf)
        }
    }

    func makeTmpBuf(): KernelPoolBuffer {
        return KernelPoolBuffer(Array<Array<Float64>>(Int64(this.dw * this.sh), {_ => Array<Float64>(4, {_=>0.0})}))
    }

    public func scale(dst: ImageI, dr: Rectangle, src: ImageI, sr: Rectangle, _op: Op, opts: ?Options): Unit {
        if (this.dw != dr.dx() || this.dh != dr.dy() || this.sw != sr.dx() || this.sh != sr.dy()) {
            this.kernel.scale(dst, dr, src, sr, _op, opts)
            return
        }

        let o = opts ?? Options(None, Point(), None, Point())

        var adr = dst.bounds().intersect(dr)
        (adr, o.dstMask) = clipAffectedDestRect(adr, o.dstMask, o.dstMaskP)
        if (adr.empty() || sr.empty()) {
            return
        }

        var op = _op
        adr = adr - dr.min
        if (op == Over && (o.srcMask is NilImage) && opaque(src)) {
            op = Src
        }

        if ((src is Uniform) && (o.dstMask is NilImage) && (o.srcMask is NilImage) && sr.isIn(src.bounds())) {
            draw(dst, dr, src, src.bounds().min, op)
            return
        }

        let tmp = if (let Some(f) <- this.pool) {
            let tmpp = f.get()
            f.put(tmpp)
            tmpp
        } else {
            this.makeTmpBuf()
        }.buf

        if (!(o.srcMask is NilImage) || !sr.isIn(src.bounds())) {
            this.scaleX_Image(tmp, src, sr, o)
        } else {
            match (src) {
                case src: Gray => this.scaleX_Gray(tmp, src, sr, o)
                case src: NRGBA => this.scaleX_NRGBA(tmp, src, sr, o)
                case src: RGBA => this.scaleX_RGBA(tmp, src, sr, o)
                case src: YCbCr => match (src.subsampleRatio) {
                    case YCbCrSubsampleRatio444 => this.scaleX_YCbCr444(tmp, src, sr, o)
                    case YCbCrSubsampleRatio422 => this.scaleX_YCbCr422(tmp, src, sr, o)
                    case YCbCrSubsampleRatio420 => this.scaleX_YCbCr420(tmp, src, sr, o)
                    case YCbCrSubsampleRatio440 => this.scaleX_YCbCr440(tmp, src, sr, o)
                    case _ => this.scaleX_Image(tmp, src, sr, o)
                }
                case _ => this.scaleX_Image(tmp, src, sr, o)
            }
        }

        if (!(o.dstMask is NilImage)) {
            match (op) {
                case Over => this.scaleY_Image_Over(dst, dr, adr, tmp, o)
                case Src => this.scaleY_Image_Src(dst, dr, adr, tmp, o)
            }
        } else {
            match (op) {
                case Over => match (dst) {
                    case dst: RGBA => this.scaleY_RGBA_Over(dst, dr, adr, tmp, o)
                    case _ => this.scaleY_Image_Over(dst, dr, adr, tmp, o)
                }
                case Src => match (dst) {
                    case dst: RGBA => this.scaleY_RGBA_Src(dst, dr, adr, tmp, o)
                    case _ => this.scaleY_Image_Src(dst, dr, adr, tmp, o)
                }
            }
        }
    }

    func scaleX_Gray(tmp: Array<Array<Float64>>, src: Gray, sr: Rectangle, opts: Options): Unit {
        var t = 0
        for (y in 0..this.sh) {
            for (s in this.horizontal.sources) {
                var pr = 0.0
                for (c in this.horizontal.contribs[Int64(s.i)..Int64(s.j)]) {
                    let pi = (sr.min.y + Int64(y) - src.rect.min.y) * src.stride + (sr.min.x + Int64(c.coord) - src
                        .rect
                        .min
                        .x)
                    let pru = UInt32(src.pix[pi]) * 0x101
                    pr += Float64(pru) * c.weight
                }
                pr *= s.invTotalWeightFFFF
                tmp[t] = [
                    pr,
                    pr,
                    pr,
                    1.0
                ]
                t++
            }
        }
    }

    func scaleX_NRGBA(tmp: Array<Array<Float64>>, src: NRGBA, sr: Rectangle, opts: Options): Unit {
        var t = 0
        for (y in 0..this.sh) {
            for (s in this.horizontal.sources) {
                var (pr, pg, pb, pa) = (0.0, 0.0, 0.0, 0.0)
                for (c in this.horizontal.contribs[Int64(s.i)..Int64(s.j)]) {
                    let pi = (sr.min.y + Int64(y) - src.rect.min.y) * src.stride +
                        (sr.min.x + Int64(c.coord) - src.rect.min.x) * 4
                    let pau = UInt32(src.pix[pi + 3]) * 0x101
                    let pru = UInt32(src.pix[pi + 0]) * pau / 0xff
                    let pgu = UInt32(src.pix[pi + 1]) * pau / 0xff
                    let pbu = UInt32(src.pix[pi + 2]) * pau / 0xff
                    pr += Float64(pru) * c.weight
                    pg += Float64(pgu) * c.weight
                    pb += Float64(pbu) * c.weight
                    pa += Float64(pau) * c.weight
                }
                tmp[t] = [
                    pr * s.invTotalWeightFFFF,
                    pg * s.invTotalWeightFFFF,
                    pb * s.invTotalWeightFFFF,
                    pa * s.invTotalWeightFFFF
                ]
                t++
            }
        }
    }

    func scaleX_RGBA(tmp: Array<Array<Float64>>, src: RGBA, sr: Rectangle, opts: Options): Unit {
        var t = 0
        for (y in 0..this.sh) {
            for (s in this.horizontal.sources) {
                var (pr, pg, pb, pa) = (0.0, 0.0, 0.0, 0.0)
                for (c in this.horizontal.contribs[Int64(s.i)..Int64(s.j)]) {
                    let pi = (sr.min.y + Int64(y) - src.rect.min.y) * src.stride +
                        (sr.min.x + Int64(c.coord) - src.rect.min.x) * 4
                    let pru = UInt32(src.pix[pi + 0]) * 0x101
                    let pgu = UInt32(src.pix[pi + 1]) * 0x101
                    let pbu = UInt32(src.pix[pi + 2]) * 0x101
                    let pau = UInt32(src.pix[pi + 3]) * 0x101
                    pr += Float64(pru) * c.weight
                    pg += Float64(pgu) * c.weight
                    pb += Float64(pbu) * c.weight
                    pa += Float64(pau) * c.weight
                }
                tmp[t] = [
                    pr * s.invTotalWeightFFFF,
                    pg * s.invTotalWeightFFFF,
                    pb * s.invTotalWeightFFFF,
                    pa * s.invTotalWeightFFFF
                ]
                t++
            }
        }
    }

    func scaleX_YCbCr444(tmp: Array<Array<Float64>>, src: YCbCr, sr: Rectangle, opts: Options): Unit {
        var t = 0
        for (y in 0..this.sh) {
            for (s in this.horizontal.sources) {
                var (pr, pg, pb) = (0.0, 0.0, 0.0)
                for (c in this.horizontal.contribs[Int64(s.i)..Int64(s.j)]) {
                    let pi = (sr.min.y + Int64(y) - src.rect.min.y) * src.yStride + (sr.min.x + Int64(c.coord) - src
                        .rect
                        .min
                        .x)
                    let pj = (sr.min.y + Int64(y) - src.rect.min.y) * src.cStride + (sr.min.x + Int64(c.coord) - src
                        .rect
                        .min
                        .x)

                    // This is an inline version of image/color/ycbcr.go's YCbCr.RGBA method.
                    let pyy1 = Int64(src.y[pi]) * 0x10101
                    let pcb1 = Int64(src.cb[pj]) - 128
                    let pcr1 = Int64(src.cr[pj]) - 128
                    var pru = (pyy1 + 91881 * pcr1) >> 8
                    var pgu = (pyy1 - 22554 * pcb1 - 46802 * pcr1) >> 8
                    var pbu = (pyy1 + 116130 * pcb1) >> 8
                    if (pru < 0) {
                        pru = 0
                    } else if (pru > 0xffff) {
                        pru = 0xffff
                    }
                    if (pgu < 0) {
                        pgu = 0
                    } else if (pgu > 0xffff) {
                        pgu = 0xffff
                    }
                    if (pbu < 0) {
                        pbu = 0
                    } else if (pbu > 0xffff) {
                        pbu = 0xffff
                    }

                    pr += Float64(pru) * c.weight
                    pg += Float64(pgu) * c.weight
                    pb += Float64(pbu) * c.weight
                }
                tmp[t] = [
                    pr * s.invTotalWeightFFFF,
                    pg * s.invTotalWeightFFFF,
                    pb * s.invTotalWeightFFFF,
                    1.0
                ]
                t++
            }
        }
    }

    func scaleX_YCbCr422(tmp: Array<Array<Float64>>, src: YCbCr, sr: Rectangle, opts: Options): Unit {
        var t = 0
        for (y in 0..this.sh) {
            for (s in this.horizontal.sources) {
                var (pr, pg, pb) = (0.0, 0.0, 0.0)
                for (c in this.horizontal.contribs[Int64(s.i)..Int64(s.j)]) {
                    let pi = (sr.min.y + Int64(y) - src.rect.min.y) * src.yStride + (sr.min.x + Int64(c.coord) - src
                        .rect
                        .min
                        .x)
                    let pj = (sr.min.y + Int64(y) - src.rect.min.y) * src.cStride + ((sr.min.x + Int64(c.coord)) / 2 -
                        src.rect.min.x / 2)

                    // This is an inline version of image/color/ycbcr.go's YCbCr.RGBA method.
                    let pyy1 = Int64(src.y[pi]) * 0x10101
                    let pcb1 = Int64(src.cb[pj]) - 128
                    let pcr1 = Int64(src.cr[pj]) - 128
                    var pru = (pyy1 + 91881 * pcr1) >> 8
                    var pgu = (pyy1 - 22554 * pcb1 - 46802 * pcr1) >> 8
                    var pbu = (pyy1 + 116130 * pcb1) >> 8
                    if (pru < 0) {
                        pru = 0
                    } else if (pru > 0xffff) {
                        pru = 0xffff
                    }
                    if (pgu < 0) {
                        pgu = 0
                    } else if (pgu > 0xffff) {
                        pgu = 0xffff
                    }
                    if (pbu < 0) {
                        pbu = 0
                    } else if (pbu > 0xffff) {
                        pbu = 0xffff
                    }

                    pr += Float64(pru) * c.weight
                    pg += Float64(pgu) * c.weight
                    pb += Float64(pbu) * c.weight
                }
                tmp[t] = [
                    pr * s.invTotalWeightFFFF,
                    pg * s.invTotalWeightFFFF,
                    pb * s.invTotalWeightFFFF,
                    1.0
                ]
                t++
            }
        }
    }

    func scaleX_YCbCr420(tmp: Array<Array<Float64>>, src: YCbCr, sr: Rectangle, opts: Options): Unit {
        var t = 0
        for (y in 0..this.sh) {
            for (s in this.horizontal.sources) {
                var (pr, pg, pb) = (0.0, 0.0, 0.0)
                for (c in this.horizontal.contribs[Int64(s.i)..Int64(s.j)]) {
                    let pi = (sr.min.y + Int64(y) - src.rect.min.y) * src.yStride + (sr.min.x + Int64(c.coord) - src
                        .rect
                        .min
                        .x)
                    let pj = ((sr.min.y + Int64(y)) / 2 - src.rect.min.y / 2) * src.cStride + ((sr.min.x + Int64(c.coord)) /
                        2 - src.rect.min.x / 2)

                    // This is an inline version of image/color/ycbcr.go's YCbCr.RGBA method.
                    let pyy1 = Int64(src.y[pi]) * 0x10101
                    let pcb1 = Int64(src.cb[pj]) - 128
                    let pcr1 = Int64(src.cr[pj]) - 128
                    var pru = (pyy1 + 91881 * pcr1) >> 8
                    var pgu = (pyy1 - 22554 * pcb1 - 46802 * pcr1) >> 8
                    var pbu = (pyy1 + 116130 * pcb1) >> 8
                    if (pru < 0) {
                        pru = 0
                    } else if (pru > 0xffff) {
                        pru = 0xffff
                    }
                    if (pgu < 0) {
                        pgu = 0
                    } else if (pgu > 0xffff) {
                        pgu = 0xffff
                    }
                    if (pbu < 0) {
                        pbu = 0
                    } else if (pbu > 0xffff) {
                        pbu = 0xffff
                    }

                    pr += Float64(pru) * c.weight
                    pg += Float64(pgu) * c.weight
                    pb += Float64(pbu) * c.weight
                }
                tmp[t] = [
                    pr * s.invTotalWeightFFFF,
                    pg * s.invTotalWeightFFFF,
                    pb * s.invTotalWeightFFFF,
                    1.0
                ]
                t++
            }
        }
    }

    func scaleX_YCbCr440(tmp: Array<Array<Float64>>, src: YCbCr, sr: Rectangle, opts: Options): Unit {
        var t = 0
        for (y in 0..this.sh) {
            for (s in this.horizontal.sources) {
                var (pr, pg, pb) = (0.0, 0.0, 0.0)
                for (c in this.horizontal.contribs[Int64(s.i)..Int64(s.j)]) {
                    let pi = (sr.min.y + Int64(y) - src.rect.min.y) * src.yStride + (sr.min.x + Int64(c.coord) - src
                        .rect
                        .min
                        .x)
                    let pj = ((sr.min.y + Int64(y)) / 2 - src.rect.min.y / 2) * src.cStride + (sr.min.x + Int64(c.coord) -
                        src.rect.min.x)

                    // This is an inline version of image/color/ycbcr.go's YCbCr.RGBA method.
                    let pyy1 = Int64(src.y[pi]) * 0x10101
                    let pcb1 = Int64(src.cb[pj]) - 128
                    let pcr1 = Int64(src.cr[pj]) - 128
                    var pru = (pyy1 + 91881 * pcr1) >> 8
                    var pgu = (pyy1 - 22554 * pcb1 - 46802 * pcr1) >> 8
                    var pbu = (pyy1 + 116130 * pcb1) >> 8
                    if (pru < 0) {
                        pru = 0
                    } else if (pru > 0xffff) {
                        pru = 0xffff
                    }
                    if (pgu < 0) {
                        pgu = 0
                    } else if (pgu > 0xffff) {
                        pgu = 0xffff
                    }
                    if (pbu < 0) {
                        pbu = 0
                    } else if (pbu > 0xffff) {
                        pbu = 0xffff
                    }

                    pr += Float64(pru) * c.weight
                    pg += Float64(pgu) * c.weight
                    pb += Float64(pbu) * c.weight
                }
                tmp[t] = [
                    pr * s.invTotalWeightFFFF,
                    pg * s.invTotalWeightFFFF,
                    pb * s.invTotalWeightFFFF,
                    1.0
                ]
                t++
            }
        }
    }

    func scaleX_Image(tmp: Array<Array<Float64>>, src: Image, sr: Rectangle, opts: Options): Unit {
        var t = 0
        let (srcMask, smp) = (opts.srcMask, opts.srcMaskP)
        for (y in 0..this.sh) {
            for (s in this.horizontal.sources) {
                var (pr, pg, pb, pa) = (0.0, 0.0, 0.0, 0.0)
                for (c in this.horizontal.contribs[Int64(s.i)..Int64(s.j)]) {
                    var (pru, pgu, pbu, pau) = src.at(sr.min.x + Int64(c.coord), sr.min.y + Int64(y)).rgba()
                    if (!(srcMask is NilImage)) {
                        let (_, _, _, ma) = srcMask
                            .at(smp.x + sr.min.x + Int64(c.coord), smp.y + sr.min.y + Int64(y))
                            .rgba()
                        pru = pru * ma / 0xffff
                        pgu = pgu * ma / 0xffff
                        pbu = pbu * ma / 0xffff
                        pau = pau * ma / 0xffff
                    }
                    pr += Float64(pru) * c.weight
                    pg += Float64(pgu) * c.weight
                    pb += Float64(pbu) * c.weight
                    pa += Float64(pau) * c.weight
                }
                tmp[t] = [
                    pr * s.invTotalWeightFFFF,
                    pg * s.invTotalWeightFFFF,
                    pb * s.invTotalWeightFFFF,
                    pa * s.invTotalWeightFFFF
                ]
                t++
            }
        }
    }

    func scaleY_RGBA_Over(dst: RGBA, dr: Rectangle, adr: Rectangle, tmp: Array<Array<Float64>>, opts: Options): Unit {
        for (dx in adr.min.x..adr.max.x) {
            var d = (dr.min.y + adr.min.y - dst.rect.min.y) * dst.stride + (dr.min.x + Int64(dx) - dst.rect.min.x) * 4
            for (s in this.vertical.sources[adr.min.y..adr.max.y]) {
                var (pr, pg, pb, pa) = (0.0, 0.0, 0.0, 0.0)
                for (c in this.horizontal.contribs[Int64(s.i)..Int64(s.j)]) {
                    let p = tmp[c.coord * this.dw + dx]
                    pr += p[0] * c.weight
                    pg += p[1] * c.weight
                    pb += p[2] * c.weight
                    pa += p[3] * c.weight
                }

                if (pr > pa) {
                    pr = pa
                }
                if (pg > pa) {
                    pg = pa
                }
                if (pb > pa) {
                    pb = pa
                }

                let pr0 = UInt32(ftou(pr * s.invTotalWeight))
                let pg0 = UInt32(ftou(pg * s.invTotalWeight))
                let pb0 = UInt32(ftou(pb * s.invTotalWeight))
                let pa0 = UInt32(ftou(pa * s.invTotalWeight))
                let pa1 = (0xffff - UInt32(pa0)) * 0x101
                dst.pix[d + 0] = UInt8((UInt32(dst.pix[d + 0]) * pa1 / 0xffff + pr0) >> 8)
                dst.pix[d + 1] = UInt8((UInt32(dst.pix[d + 1]) * pa1 / 0xffff + pg0) >> 8)
                dst.pix[d + 2] = UInt8((UInt32(dst.pix[d + 2]) * pa1 / 0xffff + pb0) >> 8)
                dst.pix[d + 3] = UInt8((UInt32(dst.pix[d + 3]) * pa1 / 0xffff + pa0) >> 8)
                d += dst.stride
            }
        }
    }

    func scaleY_RGBA_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, tmp: Array<Array<Float64>>, opts: Options): Unit {
        for (dx in adr.min.x..adr.max.x) {
            var d = (dr.min.y + adr.min.y - dst.rect.min.y) * dst.stride + (dr.min.x + Int64(dx) - dst.rect.min.x) * 4
            for (s in this.vertical.sources[adr.min.y..adr.max.y]) {
                var (pr, pg, pb, pa) = (0.0, 0.0, 0.0, 0.0)
                for (c in this.horizontal.contribs[Int64(s.i)..Int64(s.j)]) {
                    let p = tmp[c.coord * this.dw + dx]
                    pr += p[0] * c.weight
                    pg += p[1] * c.weight
                    pb += p[2] * c.weight
                    pa += p[3] * c.weight
                }

                if (pr > pa) {
                    pr = pa
                }
                if (pg > pa) {
                    pg = pa
                }
                if (pb > pa) {
                    pb = pa
                }

                dst.pix[d + 0] = UInt8(ftou(pr * s.invTotalWeight) >> 8)
                dst.pix[d + 1] = UInt8(ftou(pg * s.invTotalWeight) >> 8)
                dst.pix[d + 2] = UInt8(ftou(pb * s.invTotalWeight) >> 8)
                dst.pix[d + 3] = UInt8(ftou(pa * s.invTotalWeight) >> 8)
                d += dst.stride
            }
        }
    }

    func scaleY_Image_Over(dst: ImageI, dr: Rectangle, adr: Rectangle, tmp: Array<Array<Float64>>, opts: Options): Unit {
        let (dstMask, dmp) = (opts.dstMask, opts.dstMaskP)
        let dstColorRGBA64 = RGBA64C()
        for (dx in adr.min.x..adr.max.x) {
            var dy = -1
            for (s in this.vertical.sources[adr.min.y..adr.max.y]) {
                dy++
                var (pr, pg, pb, pa) = (0.0, 0.0, 0.0, 0.0)
                for (c in this.horizontal.contribs[Int64(s.i)..Int64(s.j)]) {
                    let p = tmp[c.coord * this.dw + dx]
                    pr += p[0] * c.weight
                    pg += p[1] * c.weight
                    pb += p[2] * c.weight
                    pa += p[3] * c.weight
                }

                if (pr > pa) {
                    pr = pa
                }
                if (pg > pa) {
                    pg = pa
                }
                if (pb > pa) {
                    pb = pa
                }

                let (qr, qg, qb, qa) = dst.at(dr.min.x + Int64(dx), dr.min.y + Int64(adr.min.y + dy)).rgba()
                var pr0 = UInt32(ftou(pr * s.invTotalWeight))
                var pg0 = UInt32(ftou(pg * s.invTotalWeight))
                var pb0 = UInt32(ftou(pb * s.invTotalWeight))
                var pa0 = UInt32(ftou(pa * s.invTotalWeight))
                if (!(dstMask is NilImage)) {
                    let (_, _, _, ma) = dstMask
                        .at(dmp.x + dr.min.x + Int64(dx), dmp.y + dr.min.y + Int64(adr.min.y + dy))
                        .rgba()
                    pr0 = pr0 * ma / 0xffff
                    pg0 = pg0 * ma / 0xffff
                    pb0 = pb0 * ma / 0xffff
                    pa0 = pa0 * ma / 0xffff
                }
                let pa1 = 0xffff - pa0
                dstColorRGBA64.r = UInt16(qr * pa1 / 0xffff + pr0)
                dstColorRGBA64.g = UInt16(qg * pa1 / 0xffff + pg0)
                dstColorRGBA64.b = UInt16(qb * pa1 / 0xffff + pb0)
                dstColorRGBA64.a = UInt16(qa * pa1 / 0xffff + pa0)
                dst.set(dr.min.x + Int64(dx), dr.min.y + Int64(adr.min.y + dy), dstColorRGBA64)
            }
        }
    }

    func scaleY_Image_Src(dst: ImageI, dr: Rectangle, adr: Rectangle, tmp: Array<Array<Float64>>, opts: Options): Unit {
        let (dstMask, dmp) = (opts.dstMask, opts.dstMaskP)
        let dstColorRGBA64 = RGBA64C()
        for (dx in adr.min.x..adr.max.x) {
            var dy = -1
            for (s in this.vertical.sources[adr.min.y..adr.max.y]) {
                dy++
                var (pr, pg, pb, pa) = (0.0, 0.0, 0.0, 0.0)
                for (c in this.horizontal.contribs[Int64(s.i)..Int64(s.j)]) {
                    let p = tmp[c.coord * this.dw + dx]
                    pr += p[0] * c.weight
                    pg += p[1] * c.weight
                    pb += p[2] * c.weight
                    pa += p[3] * c.weight
                }

                if (pr > pa) {
                    pr = pa
                }
                if (pg > pa) {
                    pg = pa
                }
                if (pb > pa) {
                    pb = pa
                }

                if (!(dstMask is NilImage)) {
                    let (qr, qg, qb, qa) = dst.at(dr.min.x + Int64(dx), dr.min.y + Int64(adr.min.y + dy)).rgba()
                    let (_, _, _, ma) = dstMask
                        .at(dmp.x + dr.min.x + Int64(dx), dmp.y + dr.min.y + Int64(adr.min.y + dy))
                        .rgba()
                    let pr = UInt32(ftou(pr * s.invTotalWeight)) * ma / 0xffff
                    let pg = UInt32(ftou(pg * s.invTotalWeight)) * ma / 0xffff
                    let pb = UInt32(ftou(pb * s.invTotalWeight)) * ma / 0xffff
                    let pa = UInt32(ftou(pa * s.invTotalWeight)) * ma / 0xffff
                    let pa1 = 0xffff - ma
                    dstColorRGBA64.r = UInt16(qr * pa1 / 0xffff + pr)
                    dstColorRGBA64.g = UInt16(qg * pa1 / 0xffff + pg)
                    dstColorRGBA64.b = UInt16(qb * pa1 / 0xffff + pb)
                    dstColorRGBA64.a = UInt16(qa * pa1 / 0xffff + pa)
                    dst.set(dr.min.x + Int64(dx), dr.min.y + Int64(adr.min.y + dy), dstColorRGBA64)
                } else {
                    dstColorRGBA64.r = ftou(pr * s.invTotalWeight)
                    dstColorRGBA64.g = ftou(pg * s.invTotalWeight)
                    dstColorRGBA64.b = ftou(pb * s.invTotalWeight)
                    dstColorRGBA64.a = ftou(pa * s.invTotalWeight)
                    dst.set(dr.min.x + Int64(dx), dr.min.y + Int64(adr.min.y + dy), dstColorRGBA64)
                }
            }
        }
    }
}
