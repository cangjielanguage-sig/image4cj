package image4cj.drawer

import image4cj.internals.model.*
import image4cj.image.*
import image4cj.color.*
import std.math.*

public class Kernel <: Interpolator {
    public let support: Float64

    public let at: (Float64) -> Float64

    public init(support: Float64, at: (Float64) -> Float64) {
        this.support = support
        this.at = at
    }

    public func scale(dst: ImageI, dr: Rectangle, src: ImageI, sr: Rectangle, op: Op, opts: ?Options): Unit {
        this.newScaler(dr.dx(), dr.dy(), sr.dx(), sr.dy(), false).scale(dst, dr, src, sr, op, opts)
    }

    public func newScaler(dw: Int64, dh: Int64, sw: Int64, sh: Int64): Scaler {
        return this.newScaler(dw, dh, sw, sh, true)
    }

    func newScaler(dw: Int64, dh: Int64, sw: Int64, sh: Int64, usePool: Bool): Scaler {
        return KernelScaler(
            kernel: this,
            dw: dw,
            dh: dh,
            sw: sw,
            sh: sh,
            horizontal: Distrib(this, dw, sw),
            vertical: Distrib(this, dh, sh),
            usePool: usePool
        )
    }

    public func transform(dst: ImageI, s2d: Array<Float64>, src: ImageI, sr: Rectangle, _op: Op, opts: ?Options): Unit {
        let o = opts ?? Options(None, Point(), None, Point())

        let dr = transformRect(s2d, sr)
        var adr = dst.bounds().intersect(dr)
        (adr, o.dstMask) = clipAffectedDestRect(adr, o.dstMask, o.dstMaskP)

        if (adr.empty() || sr.empty()) {
            return
        }
        var op = _op
        if (op == Over && (o.srcMask is NilImage) && opaque(src)) {
            op = Src
        }
        let d2s = invert(s2d)

        let bias = transformRect(d2s, adr).min
        bias.x--
        bias.y--
        d2s[2] -= Float64(bias.x)
        d2s[5] -= Float64(bias.y)

        adr = adr - dr.min

        if ((src is Uniform) && !(o.dstMask is NilImage) && !(o.srcMask is NilImage) && sr.isIn(src.bounds())) {
            transform_Uniform(dst, dr, adr, d2s, (src as Uniform).getOrThrow(), sr, bias, op)
            return
        }

        var xscale = abs(d2s[0])
        var s = abs(d2s[1])
        if (xscale < s) {
            xscale = s
        }
        var yscale = abs(d2s[3])
        s = abs(d2s[4])
        if (yscale < s) {
            yscale = s
        }

        if (!(o.dstMask is NilImage) || !(o.srcMask is NilImage) || !sr.isIn(src.bounds())) {
            match (op) {
                case Over => this.transform_Image_Image_Over(dst, dr, adr, d2s, src, sr, bias, xscale, yscale, o)

                case Src => this.transform_Image_Image_Src(dst, dr, adr, d2s, src, sr, bias, xscale, yscale, o)
            }
        } else {
            match (op) {
                case Over => match (dst) {
                    case dst: RGBA => match (src) {
                        case src: NRGBA => this.transform_RGBA_NRGBA_Over(dst, dr, adr, d2s, src, sr, bias, xscale,
                            yscale, o)

                        case src: RGBA => this.transform_RGBA_RGBA_Over(dst, dr, adr, d2s, src, sr, bias, xscale,
                            yscale, o)

                        case _ => this.transform_RGBA_Image_Over(dst, dr, adr, d2s, src, sr, bias, xscale, yscale, o)
                    }

                    case _ => this.transform_Image_Image_Over(dst, dr, adr, d2s, src, sr, bias, xscale, yscale, o)
                }

                case Src => match (dst) {
                    case dst: RGBA => match (src) {
                        case src: Gray => this.transform_RGBA_Gray_Src(dst, dr, adr, d2s, src, sr, bias, xscale,
                            yscale, o)

                        case src: NRGBA => this.transform_RGBA_NRGBA_Src(dst, dr, adr, d2s, src, sr, bias, xscale,
                            yscale, o)

                        case src: RGBA => this.transform_RGBA_RGBA_Src(dst, dr, adr, d2s, src, sr, bias, xscale,
                            yscale, o)

                        case src: YCbCr => match (src.subsampleRatio) {
                            case YCbCrSubsampleRatio444 => this.transform_RGBA_YCbCr444_Src(dst, dr, adr, d2s, src, sr,
                                bias, xscale, yscale, o)

                            case YCbCrSubsampleRatio422 => this.transform_RGBA_YCbCr422_Src(dst, dr, adr, d2s, src, sr,
                                bias, xscale, yscale, o)

                            case YCbCrSubsampleRatio420 => this.transform_RGBA_YCbCr420_Src(dst, dr, adr, d2s, src, sr,
                                bias, xscale, yscale, o)

                            case YCbCrSubsampleRatio440 => this.transform_RGBA_YCbCr440_Src(dst, dr, adr, d2s, src, sr,
                                bias, xscale, yscale, o)

                            case _ => this.transform_RGBA_Image_Src(dst, dr, adr, d2s, src, sr, bias, xscale, yscale, o)
                        }

                        case _ => this.transform_RGBA_Image_Src(dst, dr, adr, d2s, src, sr, bias, xscale, yscale, o)
                    }

                    case _ => this.transform_Image_Image_Src(dst, dr, adr, d2s, src, sr, bias, xscale, yscale, o)
                }
            }
        }
    }

    func transform_RGBA_Gray_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>, src: Gray,
        sr: Rectangle, bias: Point, xscale: Float64, yscale: Float64, opts: Options): Unit {
        var (xHalfWidth, xKernelArgScale) = (this.support, 1.0)
        if (xscale > 1.0) {
            xHalfWidth *= xscale
            xKernelArgScale = 1.0 / xscale
        }
        var (yHalfWidth, yKernelArgScale) = (this.support, 1.0)
        if (yscale > 1.0) {
            yHalfWidth *= yscale
            yKernelArgScale = 1.0 / yscale
        }

        let xWeights = Array<Float64>(1 + 2 * Int64(ceil(xHalfWidth)), {_=>0.0})
        let yWeights = Array<Float64>(1 + 2 * Int64(ceil(yHalfWidth)), {_=>0.0})

        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                var sx = d2s[0] * dxf + d2s[1] * dyf + d2s[2]
                var sy = d2s[3] * dxf + d2s[4] * dyf + d2s[5]
                if (!Point(Int64(sx) + bias.x, Int64(sy) + bias.y).isIn(sr)) {
                    d += 4
                    continue
                }

                sx += Float64(bias.x)
                sx -= 0.5
                var ix = Int64(floor(sx - xHalfWidth))
                if (ix < sr.min.x) {
                    ix = sr.min.x
                }
                var jx = Int64(ceil(sx + xHalfWidth))
                if (jx > sr.max.x) {
                    jx = sr.max.x
                }

                var totalXWeight = 0.0
                for (kx in ix..jx) {
                    var xWeight = 0.0
                    let t = abs((sx - Float64(kx)) * xKernelArgScale)
                    if (t < this.support) {
                        xWeight = this.at(t)
                    }
                    xWeights[kx - ix] = xWeight
                    totalXWeight += xWeight
                }
                for (x in 0..(jx - ix)) {
                    xWeights[x] /= totalXWeight
                }

                sy += Float64(bias.y)
                sy -= 0.5
                var iy = Int64(floor(sy - yHalfWidth))
                if (iy < sr.min.y) {
                    iy = sr.min.y
                }
                var jy = Int64(ceil(sy + yHalfWidth))
                if (jy > sr.max.y) {
                    jy = sr.max.y
                }

                var totalYWeight = 0.0
                for (ky in iy..jy) {
                    var yWeight = 0.0
                    let t = abs((sy - Float64(ky)) * yKernelArgScale)
                    if (t < this.support) {
                        yWeight = this.at(t)
                    }
                    yWeights[ky - iy] = yWeight
                    totalYWeight += yWeight
                }
                for (y in 0..(jy - iy)) {
                    yWeights[y] /= totalYWeight
                }

                var pr = 0.0
                for (ky in iy..jy) {
                    let yWeight = yWeights[ky - iy]
                    if (yWeight != 0.0) {
                        for (kx in ix..jx) {
                            let w = xWeights[kx - ix] * yWeight
                            if (w != 0.0) {
                                let pi = (ky - src.rect.min.y) * src.stride + (kx - src.rect.min.x)
                                let pru = UInt32(src.pix[pi]) * 0x101
                                pr += Float64(pru) * w
                            }
                        }
                    }
                }
                let out = UInt8(fffftou(pr) >> 8)
                dst.pix[d + 0] = out
                dst.pix[d + 1] = out
                dst.pix[d + 2] = out
                dst.pix[d + 3] = 0xff
                d += 4
            }
        }
    }

    func transform_RGBA_NRGBA_Over(dst: RGBA, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>,
        src: NRGBA, sr: Rectangle, bias: Point, xscale: Float64, yscale: Float64, opts: Options): Unit {
        var (xHalfWidth, xKernelArgScale) = (this.support, 1.0)
        if (xscale > 1.0) {
            xHalfWidth *= xscale
            xKernelArgScale = 1.0 / xscale
        }
        var (yHalfWidth, yKernelArgScale) = (this.support, 1.0)
        if (yscale > 1.0) {
            yHalfWidth *= yscale
            yKernelArgScale = 1.0 / yscale
        }

        let xWeights = Array<Float64>(1 + 2 * Int64(ceil(xHalfWidth)), {_=>0.0})
        let yWeights = Array<Float64>(1 + 2 * Int64(ceil(yHalfWidth)), {_=>0.0})

        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                var sx = d2s[0] * dxf + d2s[1] * dyf + d2s[2]
                var sy = d2s[3] * dxf + d2s[4] * dyf + d2s[5]
                if (!Point(Int64(sx) + bias.x, Int64(sy) + bias.y).isIn(sr)) {
                    d += 4
                    continue
                }

                sx += Float64(bias.x)
                sx -= 0.5
                var ix = Int64(floor(sx - xHalfWidth))
                if (ix < sr.min.x) {
                    ix = sr.min.x
                }
                var jx = Int64(ceil(sx + xHalfWidth))
                if (jx > sr.max.x) {
                    jx = sr.max.x
                }

                var totalXWeight = 0.0
                for (kx in ix..jx) {
                    var xWeight = 0.0
                    let t = abs((sx - Float64(kx)) * xKernelArgScale)
                    if (t < this.support) {
                        xWeight = this.at(t)
                    }
                    xWeights[kx - ix] = xWeight
                    totalXWeight += xWeight
                }
                for (x in 0..(jx - ix)) {
                    xWeights[x] /= totalXWeight
                }

                sy += Float64(bias.y)
                sy -= 0.5
                var iy = Int64(floor(sy - yHalfWidth))
                if (iy < sr.min.y) {
                    iy = sr.min.y
                }
                var jy = Int64(ceil(sy + yHalfWidth))
                if (jy > sr.max.y) {
                    jy = sr.max.y
                }

                var totalYWeight = 0.0
                for (ky in iy..jy) {
                    var yWeight = 0.0
                    let t = abs((sy - Float64(ky)) * yKernelArgScale)
                    if (t < this.support) {
                        yWeight = this.at(t)
                    }
                    yWeights[ky - iy] = yWeight
                    totalYWeight += yWeight
                }
                for (y in 0..(jy - iy)) {
                    yWeights[y] /= totalYWeight
                }

                var (pr, pg, pb, pa) = (0.0, 0.0, 0.0, 0.0)
                for (ky in iy..jy) {
                    let yWeight = yWeights[ky - iy]
                    if (yWeight != 0.0) {
                        for (kx in ix..jx) {
                            let w = xWeights[kx - ix] * yWeight
                            if (w != 0.0) {
                                let pi = (ky - src.rect.min.y) * src.stride + (kx - src.rect.min.x) * 4
                                let pau = UInt32(src.pix[pi + 3]) * 0x101
                                let pru = UInt32(src.pix[pi + 0]) * pau / 0xff
                                let pgu = UInt32(src.pix[pi + 1]) * pau / 0xff
                                let pbu = UInt32(src.pix[pi + 2]) * pau / 0xff
                                pr += Float64(pru) * w
                                pg += Float64(pgu) * w
                                pb += Float64(pbu) * w
                                pa += Float64(pau) * w
                            }
                        }
                    }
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

                let pr0 = UInt32(fffftou(pr))
                let pg0 = UInt32(fffftou(pg))
                let pb0 = UInt32(fffftou(pb))
                let pa0 = UInt32(fffftou(pa))
                let pa1 = (0xffff - UInt32(pa0)) * 0x101
                dst.pix[d + 0] = UInt8((UInt32(dst.pix[d + 0]) * pa1 / 0xffff + pr0) >> 8)
                dst.pix[d + 1] = UInt8((UInt32(dst.pix[d + 1]) * pa1 / 0xffff + pg0) >> 8)
                dst.pix[d + 2] = UInt8((UInt32(dst.pix[d + 2]) * pa1 / 0xffff + pb0) >> 8)
                dst.pix[d + 3] = UInt8((UInt32(dst.pix[d + 3]) * pa1 / 0xffff + pa0) >> 8)
                d += 4
            }
        }
    }

    func transform_RGBA_NRGBA_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>, src: NRGBA,
        sr: Rectangle, bias: Point, xscale: Float64, yscale: Float64, opts: Options): Unit {
        var (xHalfWidth, xKernelArgScale) = (this.support, 1.0)
        if (xscale > 1.0) {
            xHalfWidth *= xscale
            xKernelArgScale = 1.0 / xscale
        }
        var (yHalfWidth, yKernelArgScale) = (this.support, 1.0)
        if (yscale > 1.0) {
            yHalfWidth *= yscale
            yKernelArgScale = 1.0 / yscale
        }

        let xWeights = Array<Float64>(1 + 2 * Int64(ceil(xHalfWidth)), {_=>0.0})
        let yWeights = Array<Float64>(1 + 2 * Int64(ceil(yHalfWidth)), {_=>0.0})

        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                var sx = d2s[0] * dxf + d2s[1] * dyf + d2s[2]
                var sy = d2s[3] * dxf + d2s[4] * dyf + d2s[5]
                if (!Point(Int64(sx) + bias.x, Int64(sy) + bias.y).isIn(sr)) {
                    d += 4
                    continue
                }

                sx += Float64(bias.x)
                sx -= 0.5
                var ix = Int64(floor(sx - xHalfWidth))
                if (ix < sr.min.x) {
                    ix = sr.min.x
                }
                var jx = Int64(ceil(sx + xHalfWidth))
                if (jx > sr.max.x) {
                    jx = sr.max.x
                }

                var totalXWeight = 0.0
                for (kx in ix..jx) {
                    var xWeight = 0.0
                    let t = abs((sx - Float64(kx)) * xKernelArgScale)
                    if (t < this.support) {
                        xWeight = this.at(t)
                    }
                    xWeights[kx - ix] = xWeight
                    totalXWeight += xWeight
                }
                for (x in 0..(jx - ix)) {
                    xWeights[x] /= totalXWeight
                }

                sy += Float64(bias.y)
                sy -= 0.5
                var iy = Int64(floor(sy - yHalfWidth))
                if (iy < sr.min.y) {
                    iy = sr.min.y
                }
                var jy = Int64(ceil(sy + yHalfWidth))
                if (jy > sr.max.y) {
                    jy = sr.max.y
                }

                var totalYWeight = 0.0
                for (ky in iy..jy) {
                    var yWeight = 0.0
                    let t = abs((sy - Float64(ky)) * yKernelArgScale)
                    if (t < this.support) {
                        yWeight = this.at(t)
                    }
                    yWeights[ky - iy] = yWeight
                    totalYWeight += yWeight
                }
                for (y in 0..(jy - iy)) {
                    yWeights[y] /= totalYWeight
                }

                var (pr, pg, pb, pa) = (0.0, 0.0, 0.0, 0.0)
                for (ky in iy..jy) {
                    let yWeight = yWeights[ky - iy]
                    if (yWeight != 0.0) {
                        for (kx in ix..jx) {
                            let w = xWeights[kx - ix] * yWeight
                            if (w != 0.0) {
                                let pi = (ky - src.rect.min.y) * src.stride + (kx - src.rect.min.x) * 4
                                let pau = UInt32(src.pix[pi + 3]) * 0x101
                                let pru = UInt32(src.pix[pi + 0]) * pau / 0xff
                                let pgu = UInt32(src.pix[pi + 1]) * pau / 0xff
                                let pbu = UInt32(src.pix[pi + 2]) * pau / 0xff
                                pr += Float64(pru) * w
                                pg += Float64(pgu) * w
                                pb += Float64(pbu) * w
                                pa += Float64(pau) * w
                            }
                        }
                    }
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

                dst.pix[d + 0] = UInt8(fffftou(pr) >> 8)
                dst.pix[d + 1] = UInt8(fffftou(pg) >> 8)
                dst.pix[d + 2] = UInt8(fffftou(pb) >> 8)
                dst.pix[d + 3] = UInt8(fffftou(pa) >> 8)
                d += 4
            }
        }
    }

    func transform_RGBA_RGBA_Over(dst: RGBA, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>, src: RGBA,
        sr: Rectangle, bias: Point, xscale: Float64, yscale: Float64, opts: Options): Unit {
        var (xHalfWidth, xKernelArgScale) = (this.support, 1.0)
        if (xscale > 1.0) {
            xHalfWidth *= xscale
            xKernelArgScale = 1.0 / xscale
        }
        var (yHalfWidth, yKernelArgScale) = (this.support, 1.0)
        if (yscale > 1.0) {
            yHalfWidth *= yscale
            yKernelArgScale = 1.0 / yscale
        }

        let xWeights = Array<Float64>(1 + 2 * Int64(ceil(xHalfWidth)), {_=>0.0})
        let yWeights = Array<Float64>(1 + 2 * Int64(ceil(yHalfWidth)), {_=>0.0})

        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                var sx = d2s[0] * dxf + d2s[1] * dyf + d2s[2]
                var sy = d2s[3] * dxf + d2s[4] * dyf + d2s[5]
                if (!Point(Int64(sx) + bias.x, Int64(sy) + bias.y).isIn(sr)) {
                    d += 4
                    continue
                }

                sx += Float64(bias.x)
                sx -= 0.5
                var ix = Int64(floor(sx - xHalfWidth))
                if (ix < sr.min.x) {
                    ix = sr.min.x
                }
                var jx = Int64(ceil(sx + xHalfWidth))
                if (jx > sr.max.x) {
                    jx = sr.max.x
                }

                var totalXWeight = 0.0
                for (kx in ix..jx) {
                    var xWeight = 0.0
                    let t = abs((sx - Float64(kx)) * xKernelArgScale)
                    if (t < this.support) {
                        xWeight = this.at(t)
                    }
                    xWeights[kx - ix] = xWeight
                    totalXWeight += xWeight
                }
                for (x in 0..(jx - ix)) {
                    xWeights[x] /= totalXWeight
                }

                sy += Float64(bias.y)
                sy -= 0.5
                var iy = Int64(floor(sy - yHalfWidth))
                if (iy < sr.min.y) {
                    iy = sr.min.y
                }
                var jy = Int64(ceil(sy + yHalfWidth))
                if (jy > sr.max.y) {
                    jy = sr.max.y
                }

                var totalYWeight = 0.0
                for (ky in iy..jy) {
                    var yWeight = 0.0
                    let t = abs((sy - Float64(ky)) * yKernelArgScale)
                    if (t < this.support) {
                        yWeight = this.at(t)
                    }
                    yWeights[ky - iy] = yWeight
                    totalYWeight += yWeight
                }
                for (y in 0..(jy - iy)) {
                    yWeights[y] /= totalYWeight
                }

                var (pr, pg, pb, pa) = (0.0, 0.0, 0.0, 0.0)
                for (ky in iy..jy) {
                    let yWeight = yWeights[ky - iy]
                    if (yWeight != 0.0) {
                        for (kx in ix..jx) {
                            let w = xWeights[kx - ix] * yWeight
                            if (w != 0.0) {
                                let pi = (ky - src.rect.min.y) * src.stride + (kx - src.rect.min.x) * 4
                                let pru = UInt32(src.pix[pi + 0]) * 0x101
                                let pgu = UInt32(src.pix[pi + 1]) * 0x101
                                let pbu = UInt32(src.pix[pi + 2]) * 0x101
                                let pau = UInt32(src.pix[pi + 3]) * 0x101
                                pr += Float64(pru) * w
                                pg += Float64(pgu) * w
                                pb += Float64(pbu) * w
                                pa += Float64(pau) * w
                            }
                        }
                    }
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

                let pr0 = UInt32(fffftou(pr))
                let pg0 = UInt32(fffftou(pg))
                let pb0 = UInt32(fffftou(pb))
                let pa0 = UInt32(fffftou(pa))
                let pa1 = (0xffff - UInt32(pa0)) * 0x101
                dst.pix[d + 0] = UInt8((UInt32(dst.pix[d + 0]) * pa1 / 0xffff + pr0) >> 8)
                dst.pix[d + 1] = UInt8((UInt32(dst.pix[d + 1]) * pa1 / 0xffff + pg0) >> 8)
                dst.pix[d + 2] = UInt8((UInt32(dst.pix[d + 2]) * pa1 / 0xffff + pb0) >> 8)
                dst.pix[d + 3] = UInt8((UInt32(dst.pix[d + 3]) * pa1 / 0xffff + pa0) >> 8)

                d += 4
            }
        }
    }

    func transform_RGBA_RGBA_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>, src: RGBA,
        sr: Rectangle, bias: Point, xscale: Float64, yscale: Float64, opts: Options): Unit {
        var (xHalfWidth, xKernelArgScale) = (this.support, 1.0)
        if (xscale > 1.0) {
            xHalfWidth *= xscale
            xKernelArgScale = 1.0 / xscale
        }
        var (yHalfWidth, yKernelArgScale) = (this.support, 1.0)
        if (yscale > 1.0) {
            yHalfWidth *= yscale
            yKernelArgScale = 1.0 / yscale
        }

        let xWeights = Array<Float64>(1 + 2 * Int64(ceil(xHalfWidth)), {_=>0.0})
        let yWeights = Array<Float64>(1 + 2 * Int64(ceil(yHalfWidth)), {_=>0.0})

        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                var sx = d2s[0] * dxf + d2s[1] * dyf + d2s[2]
                var sy = d2s[3] * dxf + d2s[4] * dyf + d2s[5]
                if (!Point(Int64(sx) + bias.x, Int64(sy) + bias.y).isIn(sr)) {
                    d += 4
                    continue
                }

                sx += Float64(bias.x)
                sx -= 0.5
                var ix = Int64(floor(sx - xHalfWidth))
                if (ix < sr.min.x) {
                    ix = sr.min.x
                }
                var jx = Int64(ceil(sx + xHalfWidth))
                if (jx > sr.max.x) {
                    jx = sr.max.x
                }

                var totalXWeight = 0.0
                for (kx in ix..jx) {
                    var xWeight = 0.0
                    let t = abs((sx - Float64(kx)) * xKernelArgScale)
                    if (t < this.support) {
                        xWeight = this.at(t)
                    }
                    xWeights[kx - ix] = xWeight
                    totalXWeight += xWeight
                }
                for (x in 0..(jx - ix)) {
                    xWeights[x] /= totalXWeight
                }

                sy += Float64(bias.y)
                sy -= 0.5
                var iy = Int64(floor(sy - yHalfWidth))
                if (iy < sr.min.y) {
                    iy = sr.min.y
                }
                var jy = Int64(ceil(sy + yHalfWidth))
                if (jy > sr.max.y) {
                    jy = sr.max.y
                }

                var totalYWeight = 0.0
                for (ky in iy..jy) {
                    var yWeight = 0.0
                    let t = abs((sy - Float64(ky)) * yKernelArgScale)
                    if (t < this.support) {
                        yWeight = this.at(t)
                    }
                    yWeights[ky - iy] = yWeight
                    totalYWeight += yWeight
                }
                for (y in 0..(jy - iy)) {
                    yWeights[y] /= totalYWeight
                }

                var (pr, pg, pb, pa) = (0.0, 0.0, 0.0, 0.0)
                for (ky in iy..jy) {
                    let yWeight = yWeights[ky - iy]
                    if (yWeight != 0.0) {
                        for (kx in ix..jx) {
                            let w = xWeights[kx - ix] * yWeight
                            if (w != 0.0) {
                                let pi = (ky - src.rect.min.y) * src.stride + (kx - src.rect.min.x) * 4
                                let pru = UInt32(src.pix[pi + 0]) * 0x101
                                let pgu = UInt32(src.pix[pi + 1]) * 0x101
                                let pbu = UInt32(src.pix[pi + 2]) * 0x101
                                let pau = UInt32(src.pix[pi + 3]) * 0x101
                                pr += Float64(pru) * w
                                pg += Float64(pgu) * w
                                pb += Float64(pbu) * w
                                pa += Float64(pau) * w
                            }
                        }
                    }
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

                dst.pix[d + 0] = UInt8(fffftou(pr) >> 8)
                dst.pix[d + 1] = UInt8(fffftou(pg) >> 8)
                dst.pix[d + 2] = UInt8(fffftou(pb) >> 8)
                dst.pix[d + 3] = UInt8(fffftou(pa) >> 8)

                d += 4
            }
        }
    }

    func transform_RGBA_YCbCr444_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>,
        src: YCbCr, sr: Rectangle, bias: Point, xscale: Float64, yscale: Float64, opts: Options): Unit {
        var (xHalfWidth, xKernelArgScale) = (this.support, 1.0)
        if (xscale > 1.0) {
            xHalfWidth *= xscale
            xKernelArgScale = 1.0 / xscale
        }
        var (yHalfWidth, yKernelArgScale) = (this.support, 1.0)
        if (yscale > 1.0) {
            yHalfWidth *= yscale
            yKernelArgScale = 1.0 / yscale
        }

        let xWeights = Array<Float64>(1 + 2 * Int64(ceil(xHalfWidth)), {_=>0.0})
        let yWeights = Array<Float64>(1 + 2 * Int64(ceil(yHalfWidth)), {_=>0.0})

        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                var sx = d2s[0] * dxf + d2s[1] * dyf + d2s[2]
                var sy = d2s[3] * dxf + d2s[4] * dyf + d2s[5]
                if (!Point(Int64(sx) + bias.x, Int64(sy) + bias.y).isIn(sr)) {
                    d += 4
                    continue
                }

                sx += Float64(bias.x)
                sx -= 0.5
                var ix = Int64(floor(sx - xHalfWidth))
                if (ix < sr.min.x) {
                    ix = sr.min.x
                }
                var jx = Int64(ceil(sx + xHalfWidth))
                if (jx > sr.max.x) {
                    jx = sr.max.x
                }

                var totalXWeight = 0.0
                for (kx in ix..jx) {
                    var xWeight = 0.0
                    let t = abs((sx - Float64(kx)) * xKernelArgScale)
                    if (t < this.support) {
                        xWeight = this.at(t)
                    }
                    xWeights[kx - ix] = xWeight
                    totalXWeight += xWeight
                }
                for (x in 0..(jx - ix)) {
                    xWeights[x] /= totalXWeight
                }

                sy += Float64(bias.y)
                sy -= 0.5
                var iy = Int64(floor(sy - yHalfWidth))
                if (iy < sr.min.y) {
                    iy = sr.min.y
                }
                var jy = Int64(ceil(sy + yHalfWidth))
                if (jy > sr.max.y) {
                    jy = sr.max.y
                }

                var totalYWeight = 0.0
                for (ky in iy..jy) {
                    var yWeight = 0.0
                    let t = abs((sy - Float64(ky)) * yKernelArgScale)
                    if (t < this.support) {
                        yWeight = this.at(t)
                    }
                    yWeights[ky - iy] = yWeight
                    totalYWeight += yWeight
                }
                for (y in 0..(jy - iy)) {
                    yWeights[y] /= totalYWeight
                }

                var (pr, pg, pb) = (0.0, 0.0, 0.0)
                for (ky in iy..jy) {
                    let yWeight = yWeights[ky - iy]
                    if (yWeight != 0.0) {
                        for (kx in ix..jx) {
                            let w = xWeights[kx - ix] * yWeight
                            if (w != 0.0) {
                                let pi = (ky - src.rect.min.y) * src.yStride + (kx - src.rect.min.x)
                                let pj = (ky - src.rect.min.y) * src.cStride + (kx - src.rect.min.x)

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

                                pr += Float64(pru) * w
                                pg += Float64(pgu) * w
                                pb += Float64(pbu) * w
                            }
                        }
                    }
                }
                dst.pix[d + 0] = UInt8(fffftou(pr) >> 8)
                dst.pix[d + 1] = UInt8(fffftou(pg) >> 8)
                dst.pix[d + 2] = UInt8(fffftou(pb) >> 8)
                dst.pix[d + 3] = 0xff

                d += 4
            }
        }
    }

    func transform_RGBA_YCbCr422_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>,
        src: YCbCr, sr: Rectangle, bias: Point, xscale: Float64, yscale: Float64, opts: Options): Unit {
        var (xHalfWidth, xKernelArgScale) = (this.support, 1.0)
        if (xscale > 1.0) {
            xHalfWidth *= xscale
            xKernelArgScale = 1.0 / xscale
        }
        var (yHalfWidth, yKernelArgScale) = (this.support, 1.0)
        if (yscale > 1.0) {
            yHalfWidth *= yscale
            yKernelArgScale = 1.0 / yscale
        }

        let xWeights = Array<Float64>(1 + 2 * Int64(ceil(xHalfWidth)), {_=>0.0})
        let yWeights = Array<Float64>(1 + 2 * Int64(ceil(yHalfWidth)), {_=>0.0})

        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                var sx = d2s[0] * dxf + d2s[1] * dyf + d2s[2]
                var sy = d2s[3] * dxf + d2s[4] * dyf + d2s[5]
                if (!Point(Int64(sx) + bias.x, Int64(sy) + bias.y).isIn(sr)) {
                    d += 4
                    continue
                }

                sx += Float64(bias.x)
                sx -= 0.5
                var ix = Int64(floor(sx - xHalfWidth))
                if (ix < sr.min.x) {
                    ix = sr.min.x
                }
                var jx = Int64(ceil(sx + xHalfWidth))
                if (jx > sr.max.x) {
                    jx = sr.max.x
                }

                var totalXWeight = 0.0
                for (kx in ix..jx) {
                    var xWeight = 0.0
                    let t = abs((sx - Float64(kx)) * xKernelArgScale)
                    if (t < this.support) {
                        xWeight = this.at(t)
                    }
                    xWeights[kx - ix] = xWeight
                    totalXWeight += xWeight
                }
                for (x in 0..(jx - ix)) {
                    xWeights[x] /= totalXWeight
                }

                sy += Float64(bias.y)
                sy -= 0.5
                var iy = Int64(floor(sy - yHalfWidth))
                if (iy < sr.min.y) {
                    iy = sr.min.y
                }
                var jy = Int64(ceil(sy + yHalfWidth))
                if (jy > sr.max.y) {
                    jy = sr.max.y
                }

                var totalYWeight = 0.0
                for (ky in iy..jy) {
                    var yWeight = 0.0
                    let t = abs((sy - Float64(ky)) * yKernelArgScale)
                    if (t < this.support) {
                        yWeight = this.at(t)
                    }
                    yWeights[ky - iy] = yWeight
                    totalYWeight += yWeight
                }
                for (y in 0..(jy - iy)) {
                    yWeights[y] /= totalYWeight
                }

                var (pr, pg, pb) = (0.0, 0.0, 0.0)
                for (ky in iy..jy) {
                    let yWeight = yWeights[ky - iy]
                    if (yWeight != 0.0) {
                        for (kx in ix..jx) {
                            let w = xWeights[kx - ix] * yWeight
                            if (w != 0.0) {
                                let pi = (ky - src.rect.min.y) * src.yStride + (kx - src.rect.min.x)
                                let pj = (ky - src.rect.min.y) * src.cStride + ((kx) / 2 - src.rect.min.x / 2)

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

                                pr += Float64(pru) * w
                                pg += Float64(pgu) * w
                                pb += Float64(pbu) * w
                            }
                        }
                    }
                }
                dst.pix[d + 0] = UInt8(fffftou(pr) >> 8)
                dst.pix[d + 1] = UInt8(fffftou(pg) >> 8)
                dst.pix[d + 2] = UInt8(fffftou(pb) >> 8)
                dst.pix[d + 3] = 0xff

                d += 4
            }
        }
    }

    func transform_RGBA_YCbCr420_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>,
        src: YCbCr, sr: Rectangle, bias: Point, xscale: Float64, yscale: Float64, opts: Options): Unit {
        var (xHalfWidth, xKernelArgScale) = (this.support, 1.0)
        if (xscale > 1.0) {
            xHalfWidth *= xscale
            xKernelArgScale = 1.0 / xscale
        }
        var (yHalfWidth, yKernelArgScale) = (this.support, 1.0)
        if (yscale > 1.0) {
            yHalfWidth *= yscale
            yKernelArgScale = 1.0 / yscale
        }

        let xWeights = Array<Float64>(1 + 2 * Int64(ceil(xHalfWidth)), {_=>0.0})
        let yWeights = Array<Float64>(1 + 2 * Int64(ceil(yHalfWidth)), {_=>0.0})

        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                var sx = d2s[0] * dxf + d2s[1] * dyf + d2s[2]
                var sy = d2s[3] * dxf + d2s[4] * dyf + d2s[5]
                if (!Point(Int64(sx) + bias.x, Int64(sy) + bias.y).isIn(sr)) {
                    d += 4
                    continue
                }

                sx += Float64(bias.x)
                sx -= 0.5
                var ix = Int64(floor(sx - xHalfWidth))
                if (ix < sr.min.x) {
                    ix = sr.min.x
                }
                var jx = Int64(ceil(sx + xHalfWidth))
                if (jx > sr.max.x) {
                    jx = sr.max.x
                }

                var totalXWeight = 0.0
                for (kx in ix..jx) {
                    var xWeight = 0.0
                    let t = abs((sx - Float64(kx)) * xKernelArgScale)
                    if (t < this.support) {
                        xWeight = this.at(t)
                    }
                    xWeights[kx - ix] = xWeight
                    totalXWeight += xWeight
                }
                for (x in 0..(jx - ix)) {
                    xWeights[x] /= totalXWeight
                }

                sy += Float64(bias.y)
                sy -= 0.5
                var iy = Int64(floor(sy - yHalfWidth))
                if (iy < sr.min.y) {
                    iy = sr.min.y
                }
                var jy = Int64(ceil(sy + yHalfWidth))
                if (jy > sr.max.y) {
                    jy = sr.max.y
                }

                var totalYWeight = 0.0
                for (ky in iy..jy) {
                    var yWeight = 0.0
                    let t = abs((sy - Float64(ky)) * yKernelArgScale)
                    if (t < this.support) {
                        yWeight = this.at(t)
                    }
                    yWeights[ky - iy] = yWeight
                    totalYWeight += yWeight
                }
                for (y in 0..(jy - iy)) {
                    yWeights[y] /= totalYWeight
                }

                var (pr, pg, pb) = (0.0, 0.0, 0.0)
                for (ky in iy..jy) {
                    let yWeight = yWeights[ky - iy]
                    if (yWeight != 0.0) {
                        for (kx in ix..jx) {
                            let w = xWeights[kx - ix] * yWeight
                            if (w != 0.0) {
                                let pi = (ky - src.rect.min.y) * src.yStride + (kx - src.rect.min.x)
                                let pj = ((ky) / 2 - src.rect.min.y / 2) * src.cStride + ((kx) / 2 - src.rect.min.x / 2)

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

                                pr += Float64(pru) * w
                                pg += Float64(pgu) * w
                                pb += Float64(pbu) * w
                            }
                        }
                    }
                }
                dst.pix[d + 0] = UInt8(fffftou(pr) >> 8)
                dst.pix[d + 1] = UInt8(fffftou(pg) >> 8)
                dst.pix[d + 2] = UInt8(fffftou(pb) >> 8)
                dst.pix[d + 3] = 0xff

                d += 4
            }
        }
    }

    func transform_RGBA_YCbCr440_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>,
        src: YCbCr, sr: Rectangle, bias: Point, xscale: Float64, yscale: Float64, opts: Options): Unit {
        var (xHalfWidth, xKernelArgScale) = (this.support, 1.0)
        if (xscale > 1.0) {
            xHalfWidth *= xscale
            xKernelArgScale = 1.0 / xscale
        }
        var (yHalfWidth, yKernelArgScale) = (this.support, 1.0)
        if (yscale > 1.0) {
            yHalfWidth *= yscale
            yKernelArgScale = 1.0 / yscale
        }

        let xWeights = Array<Float64>(1 + 2 * Int64(ceil(xHalfWidth)), {_=>0.0})
        let yWeights = Array<Float64>(1 + 2 * Int64(ceil(yHalfWidth)), {_=>0.0})

        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                var sx = d2s[0] * dxf + d2s[1] * dyf + d2s[2]
                var sy = d2s[3] * dxf + d2s[4] * dyf + d2s[5]
                if (!Point(Int64(sx) + bias.x, Int64(sy) + bias.y).isIn(sr)) {
                    d += 4
                    continue
                }

                sx += Float64(bias.x)
                sx -= 0.5
                var ix = Int64(floor(sx - xHalfWidth))
                if (ix < sr.min.x) {
                    ix = sr.min.x
                }
                var jx = Int64(ceil(sx + xHalfWidth))
                if (jx > sr.max.x) {
                    jx = sr.max.x
                }

                var totalXWeight = 0.0
                for (kx in ix..jx) {
                    var xWeight = 0.0
                    let t = abs((sx - Float64(kx)) * xKernelArgScale)
                    if (t < this.support) {
                        xWeight = this.at(t)
                    }
                    xWeights[kx - ix] = xWeight
                    totalXWeight += xWeight
                }
                for (x in 0..(jx - ix)) {
                    xWeights[x] /= totalXWeight
                }

                sy += Float64(bias.y)
                sy -= 0.5
                var iy = Int64(floor(sy - yHalfWidth))
                if (iy < sr.min.y) {
                    iy = sr.min.y
                }
                var jy = Int64(ceil(sy + yHalfWidth))
                if (jy > sr.max.y) {
                    jy = sr.max.y
                }

                var totalYWeight = 0.0
                for (ky in iy..jy) {
                    var yWeight = 0.0
                    let t = abs((sy - Float64(ky)) * yKernelArgScale)
                    if (t < this.support) {
                        yWeight = this.at(t)
                    }
                    yWeights[ky - iy] = yWeight
                    totalYWeight += yWeight
                }
                for (y in 0..(jy - iy)) {
                    yWeights[y] /= totalYWeight
                }

                var (pr, pg, pb) = (0.0, 0.0, 0.0)
                for (ky in iy..jy) {
                    let yWeight = yWeights[ky - iy]
                    if (yWeight != 0.0) {
                        for (kx in ix..jx) {
                            let w = xWeights[kx - ix] * yWeight
                            if (w != 0.0) {
                                let pi = (ky - src.rect.min.y) * src.yStride + (kx - src.rect.min.x)
                                let pj = ((ky) / 2 - src.rect.min.y / 2) * src.cStride + (kx - src.rect.min.x)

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

                                pr += Float64(pru) * w
                                pg += Float64(pgu) * w
                                pb += Float64(pbu) * w
                            }
                        }
                    }
                }
                dst.pix[d + 0] = UInt8(fffftou(pr) >> 8)
                dst.pix[d + 1] = UInt8(fffftou(pg) >> 8)
                dst.pix[d + 2] = UInt8(fffftou(pb) >> 8)
                dst.pix[d + 3] = 0xff

                d += 4
            }
        }
    }

    func transform_RGBA_Image_Over(dst: RGBA, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>, src: ImageI,
        sr: Rectangle, bias: Point, xscale: Float64, yscale: Float64, opts: Options): Unit {
        var (xHalfWidth, xKernelArgScale) = (this.support, 1.0)
        if (xscale > 1.0) {
            xHalfWidth *= xscale
            xKernelArgScale = 1.0 / xscale
        }
        var (yHalfWidth, yKernelArgScale) = (this.support, 1.0)
        if (yscale > 1.0) {
            yHalfWidth *= yscale
            yKernelArgScale = 1.0 / yscale
        }

        let xWeights = Array<Float64>(1 + 2 * Int64(ceil(xHalfWidth)), {_=>0.0})
        let yWeights = Array<Float64>(1 + 2 * Int64(ceil(yHalfWidth)), {_=>0.0})

        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                var sx = d2s[0] * dxf + d2s[1] * dyf + d2s[2]
                var sy = d2s[3] * dxf + d2s[4] * dyf + d2s[5]
                if (!Point(Int64(sx) + bias.x, Int64(sy) + bias.y).isIn(sr)) {
                    d += 4
                    continue
                }

                sx += Float64(bias.x)
                sx -= 0.5
                var ix = Int64(floor(sx - xHalfWidth))
                if (ix < sr.min.x) {
                    ix = sr.min.x
                }
                var jx = Int64(ceil(sx + xHalfWidth))
                if (jx > sr.max.x) {
                    jx = sr.max.x
                }

                var totalXWeight = 0.0
                for (kx in ix..jx) {
                    var xWeight = 0.0
                    let t = abs((sx - Float64(kx)) * xKernelArgScale)
                    if (t < this.support) {
                        xWeight = this.at(t)
                    }
                    xWeights[kx - ix] = xWeight
                    totalXWeight += xWeight
                }
                for (x in 0..(jx - ix)) {
                    xWeights[x] /= totalXWeight
                }

                sy += Float64(bias.y)
                sy -= 0.5
                var iy = Int64(floor(sy - yHalfWidth))
                if (iy < sr.min.y) {
                    iy = sr.min.y
                }
                var jy = Int64(ceil(sy + yHalfWidth))
                if (jy > sr.max.y) {
                    jy = sr.max.y
                }

                var totalYWeight = 0.0
                for (ky in iy..jy) {
                    var yWeight = 0.0
                    let t = abs((sy - Float64(ky)) * yKernelArgScale)
                    if (t < this.support) {
                        yWeight = this.at(t)
                    }
                    yWeights[ky - iy] = yWeight
                    totalYWeight += yWeight
                }
                for (y in 0..(jy - iy)) {
                    yWeights[y] /= totalYWeight
                }

                var (pr, pg, pb, pa) = (0.0, 0.0, 0.0, 0.0)
                for (ky in iy..jy) {
                    let yWeight = yWeights[ky - iy]
                    if (yWeight != 0.0) {
                        for (kx in ix..jx) {
                            let w = xWeights[kx - ix] * yWeight
                            if (w != 0.0) {
                                let (pru, pgu, pbu, pau) = src.at(kx, ky).rgba()
                                pr += Float64(pru) * w
                                pg += Float64(pgu) * w
                                pb += Float64(pbu) * w
                                pa += Float64(pau) * w
                            }
                        }
                    }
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

                let pr0 = UInt32(fffftou(pr))
                let pg0 = UInt32(fffftou(pg))
                let pb0 = UInt32(fffftou(pb))
                let pa0 = UInt32(fffftou(pa))
                let pa1 = (0xffff - UInt32(pa0)) * 0x101
                dst.pix[d + 0] = UInt8((UInt32(dst.pix[d + 0]) * pa1 / 0xffff + pr0) >> 8)
                dst.pix[d + 1] = UInt8((UInt32(dst.pix[d + 1]) * pa1 / 0xffff + pg0) >> 8)
                dst.pix[d + 2] = UInt8((UInt32(dst.pix[d + 2]) * pa1 / 0xffff + pb0) >> 8)
                dst.pix[d + 3] = UInt8((UInt32(dst.pix[d + 3]) * pa1 / 0xffff + pa0) >> 8)

                d += 4
            }
        }
    }

    func transform_RGBA_Image_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>, src: ImageI,
        sr: Rectangle, bias: Point, xscale: Float64, yscale: Float64, opts: Options): Unit {
        var (xHalfWidth, xKernelArgScale) = (this.support, 1.0)
        if (xscale > 1.0) {
            xHalfWidth *= xscale
            xKernelArgScale = 1.0 / xscale
        }
        var (yHalfWidth, yKernelArgScale) = (this.support, 1.0)
        if (yscale > 1.0) {
            yHalfWidth *= yscale
            yKernelArgScale = 1.0 / yscale
        }

        let xWeights = Array<Float64>(1 + 2 * Int64(ceil(xHalfWidth)), {_=>0.0})
        let yWeights = Array<Float64>(1 + 2 * Int64(ceil(yHalfWidth)), {_=>0.0})

        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                var sx = d2s[0] * dxf + d2s[1] * dyf + d2s[2]
                var sy = d2s[3] * dxf + d2s[4] * dyf + d2s[5]
                if (!Point(Int64(sx) + bias.x, Int64(sy) + bias.y).isIn(sr)) {
                    d += 4
                    continue
                }

                sx += Float64(bias.x)
                sx -= 0.5
                var ix = Int64(floor(sx - xHalfWidth))
                if (ix < sr.min.x) {
                    ix = sr.min.x
                }
                var jx = Int64(ceil(sx + xHalfWidth))
                if (jx > sr.max.x) {
                    jx = sr.max.x
                }

                var totalXWeight = 0.0
                for (kx in ix..jx) {
                    var xWeight = 0.0
                    let t = abs((sx - Float64(kx)) * xKernelArgScale)
                    if (t < this.support) {
                        xWeight = this.at(t)
                    }
                    xWeights[kx - ix] = xWeight
                    totalXWeight += xWeight
                }
                for (x in 0..(jx - ix)) {
                    xWeights[x] /= totalXWeight
                }

                sy += Float64(bias.y)
                sy -= 0.5
                var iy = Int64(floor(sy - yHalfWidth))
                if (iy < sr.min.y) {
                    iy = sr.min.y
                }
                var jy = Int64(ceil(sy + yHalfWidth))
                if (jy > sr.max.y) {
                    jy = sr.max.y
                }

                var totalYWeight = 0.0
                for (ky in iy..jy) {
                    var yWeight = 0.0
                    let t = abs((sy - Float64(ky)) * yKernelArgScale)
                    if (t < this.support) {
                        yWeight = this.at(t)
                    }
                    yWeights[ky - iy] = yWeight
                    totalYWeight += yWeight
                }
                for (y in 0..(jy - iy)) {
                    yWeights[y] /= totalYWeight
                }

                var (pr, pg, pb, pa) = (0.0, 0.0, 0.0, 0.0)
                for (ky in iy..jy) {
                    let yWeight = yWeights[ky - iy]
                    if (yWeight != 0.0) {
                        for (kx in ix..jx) {
                            let w = xWeights[kx - ix] * yWeight
                            if (w != 0.0) {
                                let (pru, pgu, pbu, pau) = src.at(kx, ky).rgba()
                                pr += Float64(pru) * w
                                pg += Float64(pgu) * w
                                pb += Float64(pbu) * w
                                pa += Float64(pau) * w
                            }
                        }
                    }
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

                dst.pix[d + 0] = UInt8(fffftou(pr) >> 8)
                dst.pix[d + 1] = UInt8(fffftou(pg) >> 8)
                dst.pix[d + 2] = UInt8(fffftou(pb) >> 8)
                dst.pix[d + 3] = UInt8(fffftou(pa) >> 8)

                d += 4
            }
        }
    }

    func transform_Image_Image_Over(dst: ImageI, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>, src: ImageI,
        sr: Rectangle, bias: Point, xscale: Float64, yscale: Float64, opts: Options): Unit {
        var (xHalfWidth, xKernelArgScale) = (this.support, 1.0)
        if (xscale > 1.0) {
            xHalfWidth *= xscale
            xKernelArgScale = 1.0 / xscale
        }
        var (yHalfWidth, yKernelArgScale) = (this.support, 1.0)
        if (yscale > 1.0) {
            yHalfWidth *= yscale
            yKernelArgScale = 1.0 / yscale
        }

        let xWeights = Array<Float64>(1 + 2 * Int64(ceil(xHalfWidth)), {_=>0.0})
        let yWeights = Array<Float64>(1 + 2 * Int64(ceil(yHalfWidth)), {_=>0.0})

        let (srcMask, smp) = (opts.srcMask, opts.srcMaskP)
        let (dstMask, dmp) = (opts.dstMask, opts.dstMaskP)
        let dstColorRGBA64 = RGBA64C()

        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                var sx = d2s[0] * dxf + d2s[1] * dyf + d2s[2]
                var sy = d2s[3] * dxf + d2s[4] * dyf + d2s[5]
                if (!Point(Int64(sx) + bias.x, Int64(sy) + bias.y).isIn(sr)) {
                    continue
                }

                sx += Float64(bias.x)
                sx -= 0.5
                var ix = Int64(floor(sx - xHalfWidth))
                if (ix < sr.min.x) {
                    ix = sr.min.x
                }
                var jx = Int64(ceil(sx + xHalfWidth))
                if (jx > sr.max.x) {
                    jx = sr.max.x
                }

                var totalXWeight = 0.0
                for (kx in ix..jx) {
                    var xWeight = 0.0
                    let t = abs((sx - Float64(kx)) * xKernelArgScale)
                    if (t < this.support) {
                        xWeight = this.at(t)
                    }
                    xWeights[kx - ix] = xWeight
                    totalXWeight += xWeight
                }
                for (x in 0..(jx - ix)) {
                    xWeights[x] /= totalXWeight
                }

                sy += Float64(bias.y)
                sy -= 0.5
                var iy = Int64(floor(sy - yHalfWidth))
                if (iy < sr.min.y) {
                    iy = sr.min.y
                }
                var jy = Int64(ceil(sy + yHalfWidth))
                if (jy > sr.max.y) {
                    jy = sr.max.y
                }

                var totalYWeight = 0.0
                for (ky in iy..jy) {
                    var yWeight = 0.0
                    let t = abs((sy - Float64(ky)) * yKernelArgScale)
                    if (t < this.support) {
                        yWeight = this.at(t)
                    }
                    yWeights[ky - iy] = yWeight
                    totalYWeight += yWeight
                }
                for (y in 0..jy - iy) {
                    yWeights[y] /= totalYWeight
                }

                var (pr, pg, pb, pa) = (0.0, 0.0, 0.0, 0.0)
                for (ky in iy..jy) {
                    let yWeight = yWeights[ky - iy]
                    if (yWeight != 0.0) {
                        for (kx in ix..jx) {
                            let w = xWeights[kx - ix] * yWeight
                            if (w != 0.0) {
                                var (pru, pgu, pbu, pau) = src.at(kx, ky).rgba()
                                if (!(srcMask is NilImage)) {
                                    let (_, _, _, ma) = srcMask.at(smp.x + kx, smp.y + ky).rgba()
                                    pru = pru * ma / 0xffff
                                    pgu = pgu * ma / 0xffff
                                    pbu = pbu * ma / 0xffff
                                    pau = pau * ma / 0xffff
                                }
                                pr += Float64(pru) * w
                                pg += Float64(pgu) * w
                                pb += Float64(pbu) * w
                                pa += Float64(pau) * w
                            }
                        }
                    }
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

                let (qr, qg, qb, qa) = dst.at(dr.min.x + Int64(dx), dr.min.y + Int64(dy)).rgba()
                var pr0 = UInt32(fffftou(pr))
                var pg0 = UInt32(fffftou(pg))
                var pb0 = UInt32(fffftou(pb))
                var pa0 = UInt32(fffftou(pa))
                if (!(dstMask is NilImage)) {
                    let (_, _, _, ma) = dstMask.at(dmp.x + dr.min.x + Int64(dx), dmp.y + dr.min.y + Int64(dy)).rgba()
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
                dst.set(dr.min.x + Int64(dx), dr.min.y + Int64(dy), dstColorRGBA64)
            }
        }
    }

    func transform_Image_Image_Src(dst: ImageI, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>, src: ImageI,
        sr: Rectangle, bias: Point, xscale: Float64, yscale: Float64, opts: Options): Unit {
        var (xHalfWidth, xKernelArgScale) = (this.support, 1.0)
        if (xscale > 1.0) {
            xHalfWidth *= xscale
            xKernelArgScale = 1.0 / xscale
        }
        var (yHalfWidth, yKernelArgScale) = (this.support, 1.0)
        if (yscale > 1.0) {
            yHalfWidth *= yscale
            yKernelArgScale = 1.0 / yscale
        }

        let xWeights = Array<Float64>(1 + 2 * Int64(ceil(xHalfWidth)), {_=>0.0})
        let yWeights = Array<Float64>(1 + 2 * Int64(ceil(yHalfWidth)), {_=>0.0})

        let (srcMask, smp) = (opts.srcMask, opts.srcMaskP)
        let (dstMask, dmp) = (opts.dstMask, opts.dstMaskP)
        let dstColorRGBA64 = RGBA64C()

        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                var sx = d2s[0] * dxf + d2s[1] * dyf + d2s[2]
                var sy = d2s[3] * dxf + d2s[4] * dyf + d2s[5]
                if (!Point(Int64(sx) + bias.x, Int64(sy) + bias.y).isIn(sr)) {
                    continue
                }

                sx += Float64(bias.x)
                sx -= 0.5
                var ix = Int64(floor(sx - xHalfWidth))
                if (ix < sr.min.x) {
                    ix = sr.min.x
                }
                var jx = Int64(ceil(sx + xHalfWidth))
                if (jx > sr.max.x) {
                    jx = sr.max.x
                }

                var totalXWeight = 0.0
                for (kx in ix..jx) {
                    var xWeight = 0.0
                    let t = abs((sx - Float64(kx)) * xKernelArgScale)
                    if (t < this.support) {
                        xWeight = this.at(t)
                    }
                    xWeights[kx - ix] = xWeight
                    totalXWeight += xWeight
                }
                for (x in 0..(jx - ix)) {
                    xWeights[x] /= totalXWeight
                }

                sy += Float64(bias.y)
                sy -= 0.5
                var iy = Int64(floor(sy - yHalfWidth))
                if (iy < sr.min.y) {
                    iy = sr.min.y
                }
                var jy = Int64(ceil(sy + yHalfWidth))
                if (jy > sr.max.y) {
                    jy = sr.max.y
                }

                var totalYWeight = 0.0
                for (ky in iy..jy) {
                    var yWeight = 0.0
                    let t = abs((sy - Float64(ky)) * yKernelArgScale)
                    if (t < this.support) {
                        yWeight = this.at(t)
                    }
                    yWeights[ky - iy] = yWeight
                    totalYWeight += yWeight
                }
                for (y in 0..jy - iy) {
                    yWeights[y] /= totalYWeight
                }

                var (pr, pg, pb, pa) = (0.0, 0.0, 0.0, 0.0)
                for (ky in iy..jy) {
                    let yWeight = yWeights[ky - iy]
                    if (yWeight != 0.0) {
                        for (kx in ix..jx) {
                            let w = xWeights[kx - ix] * yWeight
                            if (w != 0.0) {
                                var (pru, pgu, pbu, pau) = src.at(kx, ky).rgba()
                                if (!(srcMask is NilImage)) {
                                    let (_, _, _, ma) = srcMask.at(smp.x + kx, smp.y + ky).rgba()
                                    pru = pru * ma / 0xffff
                                    pgu = pgu * ma / 0xffff
                                    pbu = pbu * ma / 0xffff
                                    pau = pau * ma / 0xffff
                                }
                                pr += Float64(pru) * w
                                pg += Float64(pgu) * w
                                pb += Float64(pbu) * w
                                pa += Float64(pau) * w
                            }
                        }
                    }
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
                    let (qr, qg, qb, qa) = dst.at(dr.min.x + Int64(dx), dr.min.y + Int64(dy)).rgba()
                    let (_, _, _, ma) = dstMask.at(dmp.x + dr.min.x + Int64(dx), dmp.y + dr.min.y + Int64(dy)).rgba()
                    let pr = UInt32(fffftou(pr)) * ma / 0xffff
                    let pg = UInt32(fffftou(pg)) * ma / 0xffff
                    let pb = UInt32(fffftou(pb)) * ma / 0xffff
                    let pa = UInt32(fffftou(pa)) * ma / 0xffff
                    let pa1 = 0xffff - ma
                    dstColorRGBA64.r = UInt16(qr * pa1 / 0xffff + pr)
                    dstColorRGBA64.g = UInt16(qg * pa1 / 0xffff + pg)
                    dstColorRGBA64.b = UInt16(qb * pa1 / 0xffff + pb)
                    dstColorRGBA64.a = UInt16(qa * pa1 / 0xffff + pa)
                    dst.set(dr.min.x + Int64(dx), dr.min.y + Int64(dy), dstColorRGBA64)
                } else {
                    dstColorRGBA64.r = fffftou(pr)
                    dstColorRGBA64.g = fffftou(pg)
                    dstColorRGBA64.b = fffftou(pb)
                    dstColorRGBA64.a = fffftou(pa)
                    dst.set(dr.min.x + Int64(dx), dr.min.y + Int64(dy), dstColorRGBA64)
                }
            }
        }
    }
}
