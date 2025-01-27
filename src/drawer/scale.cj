package image4cj.drawer

import image4cj.internals.model.*
import image4cj.image.*
import image4cj.color.*
import std.math.*
import std.collection.*

public interface Scaler {
    func scale(dst: ImageI, dr: Rectangle, src: ImageI, sr: Rectangle, op: Op, opts: ?Options): Unit
}

public interface Transformer {
    func transform(dst: ImageI, m: Array<Float64>, src: ImageI, sr: Rectangle, op: Op, opts: ?Options): Unit
}

public class Options {
    public var dstMask: Image
    public let dstMaskP: Point
    public let srcMask: Image
    public let srcMaskP: Point

    public init(dstMask: ?Image, dstMaskP: Point, srcMask: ?Image, srcMaskP: Point) {
        this.dstMask = dstMask ?? NilImage()
        this.dstMaskP = dstMaskP
        this.srcMask = srcMask ?? NilImage()
        this.srcMaskP = srcMaskP
    }
}

public interface Interpolator <: Scaler & Transformer {}

public let NearestNeighbor: Interpolator = NnInterpolator()
public let BiLinear = Kernel(1.0, {t => 1.0 - t})
public let CatmullRom = Kernel(
    2.0,
    {
        t => if (t < 1.0) {
            (1.5 * t - 2.5) * t * t + 1.0
        } else {
            ((-0.5 * t + 2.5) * t - 4.0) * t + 2.0
        }
    }
)

class Distrib {
    let sources: Array<Source>
    let contribs: Array<Contrib>

    init(q: Kernel, dw: Int64, sw: Int64) {
        let scale = Float64(sw) / Float64(dw)
        var (_halfWidth, kernelArgScale) = (q.support, 1.0)

        if (scale > 1.0) {
            _halfWidth *= scale
            kernelArgScale = 1.0 / scale
        }

        let n = Box<Int64>(0)
        let halfWidth = _halfWidth
        this.sources = Array<Source>(
            Int64(dw),
            {
                x =>
                let center = (Float64(x) + 0.5) * scale - 0.5
                var i = Int64(floor(center - halfWidth))
                if (i < 0) {
                    i = 0
                }
                var j = Int64(ceil(center + halfWidth))
                if (j > sw) {
                    j = sw
                    if (j < i) {
                        j = i
                    }
                }
                n.value += j - i
                Source(i, j, center, 0.0)
            }
        )

        let contribs = ArrayList<Contrib>(Int64(n.value))
        for (k in 0..sources.size) {
            var totalWeight = 0.0
            let b = sources[k]
            let l = contribs.size
            for (coord in b.i..b.j) {
                let t = abs((b.invTotalWeight - Float64(coord)) * kernelArgScale)
                if (t >= q.support) {
                    continue
                }
                let weight = q.at(t)
                if (weight == 0.0) {
                    continue
                }
                totalWeight += weight
                contribs.add(Contrib(coord, weight))
            }
            totalWeight = 1.0 / totalWeight
            b.i = l
            b.j = contribs.size
            b.invTotalWeight = totalWeight
            b.invTotalWeightFFFF = totalWeight / Float64(0xffff)
        }
        this.contribs = contribs.toArray()
    }
}

class Source {
    var i: Int64
    var j: Int64
    var invTotalWeight: Float64
    var invTotalWeightFFFF: Float64

    init(i: Int64, j: Int64, invTotalWeight: Float64, invTotalWeightFFFF: Float64) {
        this.i = i
        this.j = j
        this.invTotalWeight = invTotalWeight
        this.invTotalWeightFFFF = invTotalWeightFFFF
    }
}

class Contrib {
    let coord: Int64
    let weight: Float64

    init(coord: Int64, weight: Float64) {
        this.coord = coord
        this.weight = weight
    }
}

func abs(f: Float64): Float64 {
    if (f < 0.0) {
        return -f
    }
    return f
}

func ftou(f: Float64): UInt16 {
    let i = Int32(Float64(0xffff) * f + 0.5)
    if (i > 0xffff) {
        return 0xffff
    }
    if (i > 0) {
        return UInt16(i)
    }
    return 0
}

func fffftou(f: Float64): UInt16 {
    let i = Int32(f + 0.5)
    if (i > 0xffff) {
        return 0xffff
    }
    if (i > 0) {
        return UInt16(i)
    }
    return 0
}

func invert(m: Array<Float64>): Array<Float64> {
    let m00 = m[3 * 1 + 1]
    let m01 = -m[3 * 0 + 1]
    let m02 = m[3 * 1 + 2] * m[3 * 0 + 1] - m[3 * 1 + 1] * m[3 * 0 + 2]
    let m10 = -m[3 * 1 + 0]
    let m11 = m[3 * 0 + 0]
    let m12 = m[3 * 1 + 0] * m[3 * 0 + 2] - m[3 * 1 + 2] * m[3 * 0 + 0]

    let det = m00 * m11 - m10 * m01

    return [
        m00 / det,
        m01 / det,
        m02 / det,
        m10 / det,
        m11 / det,
        m12 / det
    ]
}

func matMul(p: Array<Float64>, q: Array<Float64>): Array<Float64> {
    return [
        p[3 * 0 + 0] * q[3 * 0 + 0] + p[3 * 0 + 1] * q[3 * 1 + 0],
        p[3 * 0 + 0] * q[3 * 0 + 1] + p[3 * 0 + 1] * q[3 * 1 + 1],
        p[3 * 0 + 0] * q[3 * 0 + 2] + p[3 * 0 + 1] * q[3 * 1 + 2] + p[3 * 0 + 2],
        p[3 * 1 + 0] * q[3 * 0 + 0] + p[3 * 1 + 1] * q[3 * 1 + 0],
        p[3 * 1 + 0] * q[3 * 0 + 1] + p[3 * 1 + 1] * q[3 * 1 + 1],
        p[3 * 1 + 0] * q[3 * 0 + 2] + p[3 * 1 + 1] * q[3 * 1 + 2] + p[3 * 1 + 2]
    ]
}

func transformRect(s2d: Array<Float64>, sr: Rectangle): Rectangle {
    let ps = [
        Point(sr.min.x, sr.min.y),
        Point(sr.max.x, sr.min.y),
        Point(sr.min.x, sr.max.y),
        Point(sr.max.x, sr.max.y)
    ]
    let dr = Rectangle(Point(0, 0), Point(0, 0))
    for (i in 0..ps.size) {
        let p = ps[i]
        let sxf = Float64(p.x)
        let syf = Float64(p.y)
        var dx = Int64(floor(s2d[0] * sxf + s2d[1] * syf + s2d[2]))
        var dy = Int64(floor(s2d[3] * sxf + s2d[4] * syf + s2d[5]))

        if (i == 0) {
            dr.min.x = dx
            dr.min.y = dy
            dr.max.x = dx + 1
            dr.max.y = dy + 1
            continue
        }

        if (dr.min.x > dx) {
            dr.min.x = dx
        }
        dx++
        if (dr.max.x < dx) {
            dr.max.x = dx
        }

        if (dr.min.y > dy) {
            dr.min.y = dy
        }
        dy++
        if (dr.max.y < dy) {
            dr.max.y = dy
        }
    }
    return dr
}

func clipAffectedDestRect(adr: Rectangle, dstMask: Image, dstMaskP: Point): (Rectangle, Image) {
    if (dstMask is NilImage) {
        return (adr, NilImage())
    }
    match (dstMask) {
        case r: Rectangle => return (adr.intersect(r - (dstMaskP)), NilImage())

        case _ => return (adr, dstMask)
    }
}

func transform_Uniform(dst: ImageI, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>, src: Uniform, sr: Rectangle,
    bias: Point, op: Op): Unit {
    match (op) {
        case Over => match (dst) {
            case dst: RGBA =>
                let (pr, pg, pb, pa) = src.c.rgba()
                let pa1 = (0xffff - pa) * 0x101

                for (dy in adr.min.y..adr.max.y) {
                    let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
                    var d = dst.pixOffset(dr.min.x + adr.min.x, dr.min.y + Int64(dy))
                    for (dx in adr.min.x..adr.max.x) {
                        let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                        let sx0 = Int64(d2s[0] * dxf + d2s[1] * dyf + d2s[2]) + bias.x
                        let sy0 = Int64(d2s[3] * dxf + d2s[4] * dyf + d2s[5]) + bias.y
                        if (!(Point(sx0, sy0)).isIn(sr)) {
                            d += 4
                            continue
                        }
                        dst.pix[d + 0] = UInt8((UInt32(dst.pix[d + 0]) * pa1 / 0xffff + pr) >> 8)
                        dst.pix[d + 1] = UInt8((UInt32(dst.pix[d + 1]) * pa1 / 0xffff + pg) >> 8)
                        dst.pix[d + 2] = UInt8((UInt32(dst.pix[d + 2]) * pa1 / 0xffff + pb) >> 8)
                        dst.pix[d + 3] = UInt8((UInt32(dst.pix[d + 3]) * pa1 / 0xffff + pa) >> 8)
                        d += 4
                    }
                }

            case _ =>
                let (pr, pg, pb, pa) = src.c.rgba()
                let pa1 = 0xffff - pa
                let dstColorRGBA64 = RGBA64C()

                for (dy in adr.min.y..adr.max.y) {
                    let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
                    for (dx in adr.min.x..adr.max.x) {
                        let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                        let sx0 = Int64(d2s[0] * dxf + d2s[1] * dyf + d2s[2]) + bias.x
                        let sy0 = Int64(d2s[3] * dxf + d2s[4] * dyf + d2s[5]) + bias.y
                        if (!(Point(sx0, sy0)).isIn(sr)) {
                            continue
                        }
                        let (qr, qg, qb, qa) = dst.at(dr.min.x + Int64(dx), dr.min.y + Int64(dy)).rgba()
                        dstColorRGBA64.r = UInt16(qr * pa1 / 0xffff + pr)
                        dstColorRGBA64.g = UInt16(qg * pa1 / 0xffff + pg)
                        dstColorRGBA64.b = UInt16(qb * pa1 / 0xffff + pb)
                        dstColorRGBA64.a = UInt16(qa * pa1 / 0xffff + pa)
                        dst.set(dr.min.x + Int64(dx), dr.min.y + Int64(dy), dstColorRGBA64)
                    }
                }
        }

        case Src => match (dst) {
            case dst: RGBA =>
                let (pr, pg, pb, pa) = src.c.rgba()
                let pr8 = UInt8(pr >> 8)
                let pg8 = UInt8(pg >> 8)
                let pb8 = UInt8(pb >> 8)
                let pa8 = UInt8(pa >> 8)

                for (dy in adr.min.y..adr.max.y) {
                    let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
                    var d = dst.pixOffset(dr.min.x + adr.min.x, dr.min.y + Int64(dy))
                    for (dx in adr.min.x..adr.max.x) {
                        let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                        let sx0 = Int64(d2s[0] * dxf + d2s[1] * dyf + d2s[2]) + bias.x
                        let sy0 = Int64(d2s[3] * dxf + d2s[4] * dyf + d2s[5]) + bias.y
                        if (!(Point(sx0, sy0)).isIn(sr)) {
                            d += 4
                            continue
                        }
                        dst.pix[d + 0] = pr8
                        dst.pix[d + 1] = pg8
                        dst.pix[d + 2] = pb8
                        dst.pix[d + 3] = pa8
                        d += 4
                    }
                }

            case _ =>
                let (pr, pg, pb, pa) = src.c.rgba()
                let dstColorRGBA64 = RGBA64C(
                    UInt16(pr),
                    UInt16(pg),
                    UInt16(pb),
                    UInt16(pa)
                )

                for (dy in adr.min.y..adr.max.y) {
                    let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
                    for (dx in adr.min.x..adr.max.x) {
                        let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                        let sx0 = Int64(d2s[0] * dxf + d2s[1] * dyf + d2s[2]) + bias.x
                        let sy0 = Int64(d2s[3] * dxf + d2s[4] * dyf + d2s[5]) + bias.y
                        if (!(Point(sx0, sy0)).isIn(sr)) {
                            continue
                        }
                        dst.set(dr.min.x + Int64(dx), dr.min.y + Int64(dy), dstColorRGBA64)
                    }
                }
        }
    }
}

public func copy(dst: ImageI, dp: Point, src: ImageI, sr: Rectangle, op: Op, opts: ?Options): Unit {
    let o = opts ?? Options(None, Point(), None, Point())
    let dr = sr + dp - sr.min
    if (o.dstMask is NilImage) {
        drawMask(dst, dr, src, sr.min, o.srcMask, o.srcMaskP + sr.min, op)
    } else {
        NearestNeighbor.scale(dst, dr, src, sr, op, opts)
    }
}

func opaque(m: Image): Bool {
    match (m) {
        case v: Opaquer => v.opaque()

        case _ => false
    }
}
