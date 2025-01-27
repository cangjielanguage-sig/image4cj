package image4cj.drawer

import image4cj.internals.model.*
import image4cj.image.*
import image4cj.color.*

class NnInterpolator <: Interpolator {
    public func scale(dst: ImageI, dr: Rectangle, src: ImageI, sr: Rectangle, _op: Op, opts: ?Options): Unit {
        if (dr.size() == sr.size() && (opts.isNone() || (opts.getOrThrow().dstMask is NilImage))) {
            copy(dst, dr.min, src, sr, _op, opts)
            return
        }

        let o = opts ?? Options(None, Point(), None, Point())

        var adr = dst.bounds().intersect(dr)
        (adr, o.dstMask) = clipAffectedDestRect(adr, o.dstMask, o.dstMaskP)
        if (adr.empty() || sr.empty()) {
            return
        }

        adr = adr - dr.min
        var op = _op
        if (op == Over && (o.srcMask is NilImage) && opaque(src)) {
            op = Src
        }

        if (!(o.dstMask is NilImage) || !(o.srcMask is NilImage) || !sr.isIn(src.bounds())) {
            match (op) {
                case Over => this.scale_Image_Image_Over(dst, dr, adr, src, sr, o)

                case Src => this.scale_Image_Image_Src(dst, dr, adr, src, sr, o)
            }
        } else if (src is Uniform) {
            draw(dst, dr, src, src.bounds().min, op)
        } else {
            match (op) {
                case Over => match (dst) {
                    case dst: RGBA => match (src) {
                        case src: NRGBA => this.scale_RGBA_NRGBA_Over(dst, dr, adr, src, sr, o)

                        case src: RGBA => this.scale_RGBA_RGBA_Over(dst, dr, adr, src, sr, o)

                        case _ => this.scale_RGBA_Image_Over(dst, dr, adr, src, sr, o)
                    }

                    case _ => this.scale_Image_Image_Over(dst, dr, adr, src, sr, o)
                }

                case Src => match (dst) {
                    case dst: RGBA => match (src) {
                        case src: Gray => this.scale_RGBA_Gray_Src(dst, dr, adr, src, sr, o)

                        case src: NRGBA => this.scale_RGBA_NRGBA_Src(dst, dr, adr, src, sr, o)

                        case src: RGBA => this.scale_RGBA_RGBA_Src(dst, dr, adr, src, sr, o)

                        case src: YCbCr => match (src.subsampleRatio) {
                            case YCbCrSubsampleRatio444 => this.scale_RGBA_YCbCr444_Src(dst, dr, adr, src, sr, o)

                            case YCbCrSubsampleRatio422 => this.scale_RGBA_YCbCr422_Src(dst, dr, adr, src, sr, o)

                            case YCbCrSubsampleRatio420 => this.scale_RGBA_YCbCr420_Src(dst, dr, adr, src, sr, o)

                            case YCbCrSubsampleRatio440 => this.scale_RGBA_YCbCr440_Src(dst, dr, adr, src, sr, o)

                            case _ => this.scale_RGBA_Image_Src(dst, dr, adr, src, sr, o)
                        }

                        case _ => this.scale_RGBA_Image_Src(dst, dr, adr, src, sr, o)
                    }

                    case _ => this.scale_Image_Image_Src(dst, dr, adr, src, sr, o)
                }
            }
        }
    }

    public func transform(dst: ImageI, s2d: Array<Float64>, src: ImageI, sr: Rectangle, _op: Op, opts: ?Options): Unit {
        if (s2d[0] == 1.0 && s2d[1] == 0.0 && s2d[3] == 0.0 && s2d[4] == 1.0) {
            let dx = Int64(s2d[2])
            let dy = Int64(s2d[5])
            if (Float64(dx) == s2d[2] && Float64(dy) == s2d[5]) {
                copy(dst, Point(sr.min.x + dx, sr.min.x + dy), src, sr, _op, opts)
                return
            }
        }

        let o = opts ?? Options(None, Point(), None, Point())

        let dr = transformRect(s2d, sr)

        var adr = dst.bounds().intersect(dr)
        (adr, o.dstMask) = clipAffectedDestRect(adr, o.dstMask, o.dstMaskP)
        if (adr.empty() || sr.empty()) {
            return
        }
        var op = _op
        if (op == Over && o.srcMask is NilImage && opaque(src)) {
            op = Src
        }

        let d2s = invert(s2d)

        let bias = transformRect(d2s, adr).min
        bias.x--
        bias.y--
        d2s[2] -= Float64(bias.x)
        d2s[5] -= Float64(bias.y)

        adr = adr - dr.min

        if (!(o.dstMask is NilImage) || !(o.srcMask is NilImage) || !sr.isIn(src.bounds())) {
            match (op) {
                case Over => this.transform_Image_Image_Over(dst, dr, adr, d2s, src, sr, bias, o)

                case Src => this.transform_Image_Image_Src(dst, dr, adr, d2s, src, sr, bias, o)
            }
        } else if (src is Uniform) {
            transform_Uniform(dst, dr, adr, d2s, (src as Uniform).getOrThrow(), sr, bias, op)
        } else {
            match (op) {
                case Over => match (dst) {
                    case dst: RGBA => match (src) {
                        case src: NRGBA => this.transform_RGBA_NRGBA_Over(dst, dr, adr, d2s, src, sr, bias, o)

                        case src: RGBA => this.transform_RGBA_RGBA_Over(dst, dr, adr, d2s, src, sr, bias, o)

                        case _ => this.transform_RGBA_Image_Over(dst, dr, adr, d2s, src, sr, bias, o)
                    }

                    case _ => this.transform_Image_Image_Over(dst, dr, adr, d2s, src, sr, bias, o)
                }

                case Src => match (dst) {
                    case dst: RGBA => match (src) {
                        case src: Gray => this.transform_RGBA_Gray_Src(dst, dr, adr, d2s, src, sr, bias, o)

                        case src: NRGBA => this.transform_RGBA_NRGBA_Src(dst, dr, adr, d2s, src, sr, bias, o)

                        case src: RGBA => this.transform_RGBA_RGBA_Src(dst, dr, adr, d2s, src, sr, bias, o)

                        case src: YCbCr => match (src.subsampleRatio) {
                            case YCbCrSubsampleRatio444 => this.transform_RGBA_YCbCr444_Src(dst, dr, adr, d2s, src, sr,
                                bias, o)

                            case YCbCrSubsampleRatio422 => this.transform_RGBA_YCbCr422_Src(dst, dr, adr, d2s, src, sr,
                                bias, o)

                            case YCbCrSubsampleRatio420 => this.transform_RGBA_YCbCr420_Src(dst, dr, adr, d2s, src, sr,
                                bias, o)

                            case YCbCrSubsampleRatio440 => this.transform_RGBA_YCbCr440_Src(dst, dr, adr, d2s, src, sr,
                                bias, o)

                            case _ => this.transform_RGBA_Image_Src(dst, dr, adr, d2s, src, sr, bias, o)
                        }

                        case _ => this.transform_RGBA_Image_Src(dst, dr, adr, d2s, src, sr, bias, o)
                    }

                    case _ => this.transform_Image_Image_Src(dst, dr, adr, d2s, src, sr, bias, o)
                }
            }
        }
    }

    func scale_RGBA_Gray_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, src: Gray, sr: Rectangle, opts: Options): Unit {
        let dw2 = UInt64(dr.dx()) * 2
        let dh2 = UInt64(dr.dy()) * 2
        let sw = UInt64(sr.dx())
        let sh = UInt64(sr.dy())
        for (dy in adr.min.y..adr.max.y) {
            let sy = (2 * UInt64(dy) + 1) * sh / dh2
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let sx = (2 * UInt64(dx) + 1) * sw / dw2
                let pi = (sr.min.y + Int64(sy) - src.rect.min.y) * src.stride + (sr.min.x + Int64(sx) - src.rect.min.x)
                let pr = UInt32(src.pix[pi]) * 0x101
                let out = UInt8(pr >> 8)
                dst.pix[d + 0] = out
                dst.pix[d + 1] = out
                dst.pix[d + 2] = out
                dst.pix[d + 3] = 0xff
                d += 4
            }
        }
    }

    func scale_RGBA_NRGBA_Over(dst: RGBA, dr: Rectangle, adr: Rectangle, src: NRGBA, sr: Rectangle, opts: Options): Unit {
        let dw2 = UInt64(dr.dx()) * 2
        let dh2 = UInt64(dr.dy()) * 2
        let sw = UInt64(sr.dx())
        let sh = UInt64(sr.dy())
        for (dy in adr.min.y..adr.max.y) {
            let sy = (2 * UInt64(dy) + 1) * sh / dh2
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let sx = (2 * UInt64(dx) + 1) * sw / dw2
                let pi = (sr.min.y + Int64(sy) - src.rect.min.y) * src.stride + (sr.min.x + Int64(sx) - src.rect.min.x)
                let pa = UInt32(src.pix[pi + 3]) * 0x101
                let pr = UInt32(src.pix[pi + 0]) * pa / 0xff
                let pg = UInt32(src.pix[pi + 1]) * pa / 0xff
                let pb = UInt32(src.pix[pi + 2]) * pa / 0xff
                let pa1 = (0xffff - pa) * 0x101
                dst.pix[d + 0] = UInt8((UInt32(dst.pix[d + 0]) * pa1 / 0xffff + pr) >> 8)
                dst.pix[d + 1] = UInt8((UInt32(dst.pix[d + 1]) * pa1 / 0xffff + pg) >> 8)
                dst.pix[d + 2] = UInt8((UInt32(dst.pix[d + 2]) * pa1 / 0xffff + pb) >> 8)
                dst.pix[d + 3] = UInt8((UInt32(dst.pix[d + 3]) * pa1 / 0xffff + pa) >> 8)
                d += 4
            }
        }
    }

    func scale_RGBA_NRGBA_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, src: NRGBA, sr: Rectangle, opts: Options): Unit {
        let dw2 = UInt64(dr.dx()) * 2
        let dh2 = UInt64(dr.dy()) * 2
        let sw = UInt64(sr.dx())
        let sh = UInt64(sr.dy())
        for (dy in adr.min.y..adr.max.y) {
            let sy = (2 * UInt64(dy) + 1) * sh / dh2
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let sx = (2 * UInt64(dx) + 1) * sw / dw2
                let pi = (sr.min.y + Int64(sy) - src.rect.min.y) * src.stride + (sr.min.x + Int64(sx) - src.rect.min.x)
                let pa = UInt32(src.pix[pi + 3]) * 0x101
                let pr = UInt32(src.pix[pi + 0]) * pa / 0xff
                let pg = UInt32(src.pix[pi + 1]) * pa / 0xff
                let pb = UInt32(src.pix[pi + 2]) * pa / 0xff
                let pa1 = (0xffff - pa) * 0x101
                dst.pix[d + 0] = UInt8(pr >> 8)
                dst.pix[d + 1] = UInt8(pg >> 8)
                dst.pix[d + 2] = UInt8(pb >> 8)
                dst.pix[d + 3] = UInt8(pa >> 8)
                d += 4
            }
        }
    }

    func scale_RGBA_RGBA_Over(dst: RGBA, dr: Rectangle, adr: Rectangle, src: RGBA, sr: Rectangle, opts: Options): Unit {
        let dw2 = UInt64(dr.dx()) * 2
        let dh2 = UInt64(dr.dy()) * 2
        let sw = UInt64(sr.dx())
        let sh = UInt64(sr.dy())
        for (dy in adr.min.y..adr.max.y) {
            let sy = (2 * UInt64(dy) + 1) * sh / dh2
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let sx = (2 * UInt64(dx) + 1) * sw / dw2
                let pi = (sr.min.y + Int64(sy) - src.rect.min.y) * src.stride + (sr.min.x + Int64(sx) - src.rect.min.x)
                let pr = UInt32(src.pix[pi + 0]) * 0x101
                let pg = UInt32(src.pix[pi + 1]) * 0x101
                let pb = UInt32(src.pix[pi + 2]) * 0x101
                let pa = UInt32(src.pix[pi + 3]) * 0x101
                let pa1 = (0xffff - pa) * 0x101
                dst.pix[d + 0] = UInt8((UInt32(dst.pix[d + 0]) * pa1 / 0xffff + pr) >> 8)
                dst.pix[d + 1] = UInt8((UInt32(dst.pix[d + 1]) * pa1 / 0xffff + pg) >> 8)
                dst.pix[d + 2] = UInt8((UInt32(dst.pix[d + 2]) * pa1 / 0xffff + pb) >> 8)
                dst.pix[d + 3] = UInt8((UInt32(dst.pix[d + 3]) * pa1 / 0xffff + pa) >> 8)
                d += 4
            }
        }
    }

    func scale_RGBA_RGBA_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, src: RGBA, sr: Rectangle, opts: Options): Unit {
        let dw2 = UInt64(dr.dx()) * 2
        let dh2 = UInt64(dr.dy()) * 2
        let sw = UInt64(sr.dx())
        let sh = UInt64(sr.dy())
        for (dy in adr.min.y..adr.max.y) {
            let sy = (2 * UInt64(dy) + 1) * sh / dh2
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let sx = (2 * UInt64(dx) + 1) * sw / dw2
                let pi = (sr.min.y + Int64(sy) - src.rect.min.y) * src.stride + (sr.min.x + Int64(sx) - src.rect.min.x)
                let pr = UInt32(src.pix[pi + 0]) * 0x101
                let pg = UInt32(src.pix[pi + 1]) * 0x101
                let pb = UInt32(src.pix[pi + 2]) * 0x101
                let pa = UInt32(src.pix[pi + 3]) * 0x101
                dst.pix[d + 0] = UInt8(pr >> 8)
                dst.pix[d + 1] = UInt8(pg >> 8)
                dst.pix[d + 2] = UInt8(pb >> 8)
                dst.pix[d + 3] = UInt8(pa >> 8)
                d += 4
            }
        }
    }

    func scale_RGBA_YCbCr444_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, src: YCbCr, sr: Rectangle,
        opts: ?Options): Unit {
        let dw2 = UInt64(dr.dx()) * 2
        let dh2 = UInt64(dr.dy()) * 2
        let sw = UInt64(sr.dx())
        let sh = UInt64(sr.dy())
        for (dy in adr.min.y..adr.max.y) {
            let sy = (2 * UInt64(dy) + 1) * sh / dh2
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let sx = (2 * UInt64(dx) + 1) * sw / dw2
                let pi = (sr.min.y + Int64(sy) - src.rect.min.y) * src.yStride + (sr.min.x + Int64(sx) - src.rect.min.x)
                let pj = (sr.min.y + Int64(sy) - src.rect.min.y) * src.cStride + (sr.min.x + Int64(sx) - src.rect.min.x)

                // This is an inline version of image/color/ycbcr.go's YCbCr.RGBA method.
                let pyy1 = Int64(src.y[pi]) * 0x10101
                let pcb1 = Int64(src.cb[pj]) - 128
                let pcr1 = Int64(src.cr[pj]) - 128
                var pr = (pyy1 + 91881 * pcr1) >> 8
                var pg = (pyy1 - 22554 * pcb1 - 46802 * pcr1) >> 8
                var pb = (pyy1 + 116130 * pcb1) >> 8
                if (pr < 0) {
                    pr = 0
                } else if (pr > 0xffff) {
                    pr = 0xffff
                }
                if (pg < 0) {
                    pg = 0
                } else if (pg > 0xffff) {
                    pg = 0xffff
                }
                if (pb < 0) {
                    pb = 0
                } else if (pb > 0xffff) {
                    pb = 0xffff
                }
                dst.pix[d + 0] = UInt8(pr >> 8)
                dst.pix[d + 1] = UInt8(pg >> 8)
                dst.pix[d + 2] = UInt8(pb >> 8)
                dst.pix[d + 3] = 0xff
                d += 4
            }
        }
    }

    func scale_RGBA_YCbCr422_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, src: YCbCr, sr: Rectangle,
        opts: ?Options): Unit {
        let dw2 = UInt64(dr.dx()) * 2
        let dh2 = UInt64(dr.dy()) * 2
        let sw = UInt64(sr.dx())
        let sh = UInt64(sr.dy())
        for (dy in adr.min.y..adr.max.y) {
            let sy = (2 * UInt64(dy) + 1) * sh / dh2
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let sx = (2 * UInt64(dx) + 1) * sw / dw2
                let pi = (sr.min.y + Int64(sy) - src.rect.min.y) * src.yStride + (sr.min.x + Int64(sx) - src.rect.min.x)
                let pj = (sr.min.y + Int64(sy) - src.rect.min.y) * src.cStride + ((sr.min.x + Int64(sx)) / 2 -
                    src.rect.min.x / 2)

                // This is an inline version of image/color/ycbcr.go's YCbCr.RGBA method.
                let pyy1 = Int64(src.y[pi]) * 0x10101
                let pcb1 = Int64(src.cb[pj]) - 128
                let pcr1 = Int64(src.cr[pj]) - 128
                var pr = (pyy1 + 91881 * pcr1) >> 8
                var pg = (pyy1 - 22554 * pcb1 - 46802 * pcr1) >> 8
                var pb = (pyy1 + 116130 * pcb1) >> 8
                if (pr < 0) {
                    pr = 0
                } else if (pr > 0xffff) {
                    pr = 0xffff
                }
                if (pg < 0) {
                    pg = 0
                } else if (pg > 0xffff) {
                    pg = 0xffff
                }
                if (pb < 0) {
                    pb = 0
                } else if (pb > 0xffff) {
                    pb = 0xffff
                }
                dst.pix[d + 0] = UInt8(pr >> 8)
                dst.pix[d + 1] = UInt8(pg >> 8)
                dst.pix[d + 2] = UInt8(pb >> 8)
                dst.pix[d + 3] = 0xff
                d += 4
            }
        }
    }

    func scale_RGBA_YCbCr420_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, src: YCbCr, sr: Rectangle,
        opts: ?Options): Unit {
        let dw2 = UInt64(dr.dx()) * 2
        let dh2 = UInt64(dr.dy()) * 2
        let sw = UInt64(sr.dx())
        let sh = UInt64(sr.dy())
        for (dy in adr.min.y..adr.max.y) {
            let sy = (2 * UInt64(dy) + 1) * sh / dh2
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let sx = (2 * UInt64(dx) + 1) * sw / dw2
                let pi = (sr.min.y + Int64(sy) - src.rect.min.y) * src.yStride + (sr.min.x + Int64(sx) - src.rect.min.x)
                let pj = ((sr.min.y + Int64(sy)) / 2 - src.rect.min.y / 2) * src.cStride + ((sr.min.x + Int64(sx)) / 2 -
                    src.rect.min.x / 2)

                // This is an inline version of image/color/ycbcr.go's YCbCr.RGBA method.
                let pyy1 = Int64(src.y[pi]) * 0x10101
                let pcb1 = Int64(src.cb[pj]) - 128
                let pcr1 = Int64(src.cr[pj]) - 128
                var pr = (pyy1 + 91881 * pcr1) >> 8
                var pg = (pyy1 - 22554 * pcb1 - 46802 * pcr1) >> 8
                var pb = (pyy1 + 116130 * pcb1) >> 8
                if (pr < 0) {
                    pr = 0
                } else if (pr > 0xffff) {
                    pr = 0xffff
                }
                if (pg < 0) {
                    pg = 0
                } else if (pg > 0xffff) {
                    pg = 0xffff
                }
                if (pb < 0) {
                    pb = 0
                } else if (pb > 0xffff) {
                    pb = 0xffff
                }
                dst.pix[d + 0] = UInt8(pr >> 8)
                dst.pix[d + 1] = UInt8(pg >> 8)
                dst.pix[d + 2] = UInt8(pb >> 8)
                dst.pix[d + 3] = 0xff
                d += 4
            }
        }
    }

    func scale_RGBA_YCbCr440_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, src: YCbCr, sr: Rectangle,
        opts: ?Options): Unit {
        let dw2 = UInt64(dr.dx()) * 2
        let dh2 = UInt64(dr.dy()) * 2
        let sw = UInt64(sr.dx())
        let sh = UInt64(sr.dy())
        for (dy in adr.min.y..adr.max.y) {
            let sy = (2 * UInt64(dy) + 1) * sh / dh2
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let sx = (2 * UInt64(dx) + 1) * sw / dw2
                let pi = (sr.min.y + Int64(sy) - src.rect.min.y) * src.yStride + (sr.min.x + Int64(sx) - src.rect.min.x)
                let pj = ((sr.min.y + Int64(sy)) / 2 - src.rect.min.y / 2) * src.cStride + (sr.min.x + Int64(sx) - src.
                    rect.min.x)

                // This is an inline version of image/color/ycbcr.go's YCbCr.RGBA method.
                let pyy1 = Int64(src.y[pi]) * 0x10101
                let pcb1 = Int64(src.cb[pj]) - 128
                let pcr1 = Int64(src.cr[pj]) - 128
                var pr = (pyy1 + 91881 * pcr1) >> 8
                var pg = (pyy1 - 22554 * pcb1 - 46802 * pcr1) >> 8
                var pb = (pyy1 + 116130 * pcb1) >> 8
                if (pr < 0) {
                    pr = 0
                } else if (pr > 0xffff) {
                    pr = 0xffff
                }
                if (pg < 0) {
                    pg = 0
                } else if (pg > 0xffff) {
                    pg = 0xffff
                }
                if (pb < 0) {
                    pb = 0
                } else if (pb > 0xffff) {
                    pb = 0xffff
                }
                dst.pix[d + 0] = UInt8(pr >> 8)
                dst.pix[d + 1] = UInt8(pg >> 8)
                dst.pix[d + 2] = UInt8(pb >> 8)
                dst.pix[d + 3] = 0xff
                d += 4
            }
        }
    }

    func scale_RGBA_Image_Over(dst: RGBA, dr: Rectangle, adr: Rectangle, src: Image, sr: Rectangle, opts: Options): Unit {
        let dw2 = UInt64(dr.dx()) * 2
        let dh2 = UInt64(dr.dy()) * 2
        let sw = UInt64(sr.dx())
        let sh = UInt64(sr.dy())
        for (dy in adr.min.y..adr.max.y) {
            let sy = (2 * UInt64(dy) + 1) * sh / dh2
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let sx = (2 * UInt64(dx) + 1) * sw / dw2
                let (pr, pg, pb, pa) = src.at(sr.min.x + Int64(sx), sr.min.y + Int64(sy)).rgba()
                let pa1 = (0xffff - pa) * 0x101
                dst.pix[d + 0] = UInt8((UInt32(dst.pix[d + 0]) * pa1 / 0xffff + pr) >> 8)
                dst.pix[d + 1] = UInt8((UInt32(dst.pix[d + 1]) * pa1 / 0xffff + pg) >> 8)
                dst.pix[d + 2] = UInt8((UInt32(dst.pix[d + 2]) * pa1 / 0xffff + pb) >> 8)
                dst.pix[d + 3] = UInt8((UInt32(dst.pix[d + 3]) * pa1 / 0xffff + pa) >> 8)
                d += 4
            }
        }
    }

    func scale_RGBA_Image_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, src: Image, sr: Rectangle, opts: Options): Unit {
        let dw2 = UInt64(dr.dx()) * 2
        let dh2 = UInt64(dr.dy()) * 2
        let sw = UInt64(sr.dx())
        let sh = UInt64(sr.dy())
        for (dy in adr.min.y..adr.max.y) {
            let sy = (2 * UInt64(dy) + 1) * sh / dh2
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let sx = (2 * UInt64(dx) + 1) * sw / dw2
                let (pr, pg, pb, pa) = src.at(sr.min.x + Int64(sx), sr.min.y + Int64(sy)).rgba()
                dst.pix[d + 0] = UInt8(pr >> 8)
                dst.pix[d + 1] = UInt8(pg >> 8)
                dst.pix[d + 2] = UInt8(pb >> 8)
                dst.pix[d + 3] = UInt8(pa >> 8)
                d += 4
            }
        }
    }

    func scale_Image_Image_Over(dst: ImageI, dr: Rectangle, adr: Rectangle, src: Image, sr: Rectangle, opts: Options): Unit {
        let dw2 = UInt64(dr.dx()) * 2
        let dh2 = UInt64(dr.dy()) * 2
        let sw = UInt64(sr.dx())
        let sh = UInt64(sr.dy())
        let (srcMask, smp) = (opts.srcMask, opts.srcMaskP)
        let (dstMask, dmp) = (opts.dstMask, opts.dstMaskP)
        let dstColorRGBA64 = RGBA64C()
        for (dy in adr.min.y..adr.max.y) {
            let sy = (2 * UInt64(dy) + 1) * sh / dh2
            for (dx in adr.min.x..adr.max.x) {
                let sx = (2 * UInt64(dx) + 1) * sw / dw2
                var (pr, pg, pb, pa) = src.at(sr.min.x + Int64(sx), sr.min.y + Int64(sy)).rgba()
                if (!(srcMask is NilImage)) {
                    let (_, _, _, ma) = srcMask.at(smp.x + sr.min.x + Int64(sx), smp.y + sr.min.y + Int64(sy)).rgba()
                    pr = pr * ma / 0xffff
                    pg = pg * ma / 0xffff
                    pb = pb * ma / 0xffff
                    pa = pa * ma / 0xffff
                }
                let (qr, qg, qb, qa) = dst.at(dr.min.x + Int64(dx), dr.min.y + Int64(dy)).rgba()
                if (!(dstMask is NilImage)) {
                    let (_, _, _, ma) = dstMask.at(dmp.x + dr.min.x + Int64(dx), dmp.y + dr.min.y + Int64(dy)).rgba()
                    pr = pr * ma / 0xffff
                    pg = pg * ma / 0xffff
                    pb = pb * ma / 0xffff
                    pa = pa * ma / 0xffff
                }
                let pa1 = 0xffff - pa
                dstColorRGBA64.r = UInt16(qr * pa1 / 0xffff + pr)
                dstColorRGBA64.g = UInt16(qg * pa1 / 0xffff + pg)
                dstColorRGBA64.b = UInt16(qb * pa1 / 0xffff + pb)
                dstColorRGBA64.a = UInt16(qa * pa1 / 0xffff + pa)
                dst.set(dr.min.x + Int64(dx), dr.min.y + Int64(dy), dstColorRGBA64)
            }
        }
    }

    func scale_Image_Image_Src(dst: ImageI, dr: Rectangle, adr: Rectangle, src: Image, sr: Rectangle, opts: Options): Unit {
        let dw2 = UInt64(dr.dx()) * 2
        let dh2 = UInt64(dr.dy()) * 2
        let sw = UInt64(sr.dx())
        let sh = UInt64(sr.dy())
        let (srcMask, smp) = (opts.srcMask, opts.srcMaskP)
        let (dstMask, dmp) = (opts.dstMask, opts.dstMaskP)
        let dstColorRGBA64 = RGBA64C()
        for (dy in adr.min.y..adr.max.y) {
            let sy = (2 * UInt64(dy) + 1) * sh / dh2
            for (dx in adr.min.x..adr.max.x) {
                let sx = (2 * UInt64(dx) + 1) * sw / dw2
                var (pr, pg, pb, pa) = src.at(sr.min.x + Int64(sx), sr.min.y + Int64(sy)).rgba()
                if (!(srcMask is NilImage)) {
                    let (_, _, _, ma) = srcMask.at(smp.x + sr.min.x + Int64(sx), smp.y + sr.min.y + Int64(sy)).rgba()
                    pr = pr * ma / 0xffff
                    pg = pg * ma / 0xffff
                    pb = pb * ma / 0xffff
                    pa = pa * ma / 0xffff
                }
                let (qr, qg, qb, qa) = dst.at(dr.min.x + Int64(dx), dr.min.y + Int64(dy)).rgba()
                if (!(dstMask is NilImage)) {
                    let (qr, qg, qb, qa) = dst.at(dr.min.x + Int64(dx), dr.min.y + Int64(dy)).rgba()
                    let (_, _, _, ma) = dstMask.at(dmp.x + dr.min.x + Int64(dx), dmp.y + dr.min.y + Int64(dy)).rgba()
                    pr = pr * ma / 0xffff
                    pg = pg * ma / 0xffff
                    pb = pb * ma / 0xffff
                    pa = pa * ma / 0xffff
                    let pa1 = 0xffff - ma
                    dstColorRGBA64.r = UInt16(qr * pa1 / 0xffff + pr)
                    dstColorRGBA64.g = UInt16(qg * pa1 / 0xffff + pg)
                    dstColorRGBA64.b = UInt16(qb * pa1 / 0xffff + pb)
                    dstColorRGBA64.a = UInt16(qa * pa1 / 0xffff + pa)
                    dst.set(dr.min.x + Int64(dx), dr.min.y + Int64(dy), dstColorRGBA64)
                } else {
                    dstColorRGBA64.r = UInt16(pr)
                    dstColorRGBA64.g = UInt16(pg)
                    dstColorRGBA64.b = UInt16(pb)
                    dstColorRGBA64.a = UInt16(pa)
                    dst.set(dr.min.x + Int64(dx), dr.min.y + Int64(dy), dstColorRGBA64)
                }
            }
        }
    }

    func transform_RGBA_Gray_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>, src: Gray,
        sr: Rectangle, bias: Point, opts: Options): Unit {
        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                let sx0 = Int64(d2s[0] * dxf + d2s[1] * dyf + d2s[2]) + bias.x
                let sy0 = Int64(d2s[3] * dxf + d2s[4] * dyf + d2s[5]) + bias.y
                if (!Point(sx0, sy0).isIn(sr)) {
                    d += 4
                    continue
                }
                let pi = (sy0 - src.rect.min.y) * src.stride + (sx0 - src.rect.min.x)
                let pr = UInt32(src.pix[pi]) * 0x101
                let out = UInt8(pr >> 8)
                dst.pix[d + 0] = out
                dst.pix[d + 1] = out
                dst.pix[d + 2] = out
                dst.pix[d + 3] = 0xff
                d += 4
            }
        }
    }

    func transform_RGBA_NRGBA_Over(dst: RGBA, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>, src: NRGBA,
        sr: Rectangle, bias: Point, opts: Options): Unit {
        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                let sx0 = Int64(d2s[0] * dxf + d2s[1] * dyf + d2s[2]) + bias.x
                let sy0 = Int64(d2s[3] * dxf + d2s[4] * dyf + d2s[5]) + bias.y
                if (!Point(sx0, sy0).isIn(sr)) {
                    d += 4
                    continue
                }
                let pi = (sy0 - src.rect.min.y) * src.stride + (sx0 - src.rect.min.x) * 4
                let pa = UInt32(src.pix[pi + 3]) * 0x101
                let pr = UInt32(src.pix[pi + 0]) * pa / 0xff
                let pg = UInt32(src.pix[pi + 1]) * pa / 0xff
                let pb = UInt32(src.pix[pi + 2]) * pa / 0xff
                let pa1 = (0xffff - pa) * 0x101
                dst.pix[d + 0] = UInt8((UInt32(dst.pix[d + 0]) * pa1 / 0xffff + pr) >> 8)
                dst.pix[d + 1] = UInt8((UInt32(dst.pix[d + 1]) * pa1 / 0xffff + pg) >> 8)
                dst.pix[d + 2] = UInt8((UInt32(dst.pix[d + 2]) * pa1 / 0xffff + pb) >> 8)
                dst.pix[d + 3] = UInt8((UInt32(dst.pix[d + 3]) * pa1 / 0xffff + pa) >> 8)
                d += 4
            }
        }
    }

    func transform_RGBA_NRGBA_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>, src: NRGBA,
        sr: Rectangle, bias: Point, opts: Options): Unit {
        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                let sx0 = Int64(d2s[0] * dxf + d2s[1] * dyf + d2s[2]) + bias.x
                let sy0 = Int64(d2s[3] * dxf + d2s[4] * dyf + d2s[5]) + bias.y
                if (!Point(sx0, sy0).isIn(sr)) {
                    d += 4
                    continue
                }
                let pi = (sy0 - src.rect.min.y) * src.stride + (sx0 - src.rect.min.x) * 4
                let pa = UInt32(src.pix[pi + 3]) * 0x101
                let pr = UInt32(src.pix[pi + 0]) * pa / 0xff
                let pg = UInt32(src.pix[pi + 1]) * pa / 0xff
                let pb = UInt32(src.pix[pi + 2]) * pa / 0xff
                let pa1 = (0xffff - pa) * 0x101
                dst.pix[d + 0] = UInt8(pr >> 8)
                dst.pix[d + 1] = UInt8(pg >> 8)
                dst.pix[d + 2] = UInt8(pb >> 8)
                dst.pix[d + 3] = UInt8(pa >> 8)
                d += 4
            }
        }
    }

    func transform_RGBA_RGBA_Over(dst: RGBA, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>, src: RGBA,
        sr: Rectangle, bias: Point, opts: Options): Unit {
        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                let sx0 = Int64(d2s[0] * dxf + d2s[1] * dyf + d2s[2]) + bias.x
                let sy0 = Int64(d2s[3] * dxf + d2s[4] * dyf + d2s[5]) + bias.y
                if (!Point(sx0, sy0).isIn(sr)) {
                    d += 4
                    continue
                }
                let pi = (sy0 - src.rect.min.y) * src.stride + (sx0 - src.rect.min.x) * 4
                let pr = UInt32(src.pix[pi + 0]) * 0x101
                let pg = UInt32(src.pix[pi + 1]) * 0x101
                let pb = UInt32(src.pix[pi + 2]) * 0x101
                let pa = UInt32(src.pix[pi + 3]) * 0x101
                let pa1 = (0xffff - pa) * 0x101
                dst.pix[d + 0] = UInt8((UInt32(dst.pix[d + 0]) * pa1 / 0xffff + pr) >> 8)
                dst.pix[d + 1] = UInt8((UInt32(dst.pix[d + 1]) * pa1 / 0xffff + pg) >> 8)
                dst.pix[d + 2] = UInt8((UInt32(dst.pix[d + 2]) * pa1 / 0xffff + pb) >> 8)
                dst.pix[d + 3] = UInt8((UInt32(dst.pix[d + 3]) * pa1 / 0xffff + pa) >> 8)
                d += 4
            }
        }
    }

    func transform_RGBA_RGBA_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>, src: RGBA,
        sr: Rectangle, bias: Point, opts: Options): Unit {
        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                let sx0 = Int64(d2s[0] * dxf + d2s[1] * dyf + d2s[2]) + bias.x
                let sy0 = Int64(d2s[3] * dxf + d2s[4] * dyf + d2s[5]) + bias.y
                if (!Point(sx0, sy0).isIn(sr)) {
                    d += 4
                    continue
                }
                let pi = (sy0 - src.rect.min.y) * src.stride + (sx0 - src.rect.min.x) * 4
                let pr = UInt32(src.pix[pi + 0]) * 0x101
                let pg = UInt32(src.pix[pi + 1]) * 0x101
                let pb = UInt32(src.pix[pi + 2]) * 0x101
                let pa = UInt32(src.pix[pi + 3]) * 0x101
                dst.pix[d + 0] = UInt8(pr >> 8)
                dst.pix[d + 1] = UInt8(pg >> 8)
                dst.pix[d + 2] = UInt8(pb >> 8)
                dst.pix[d + 3] = UInt8(pa >> 8)
                d += 4
            }
        }
    }

    func transform_RGBA_YCbCr444_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>, src: YCbCr,
        sr: Rectangle, bias: Point, opts: Options): Unit {
        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                let sx0 = Int64(d2s[0] * dxf + d2s[1] * dyf + d2s[2]) + bias.x
                let sy0 = Int64(d2s[3] * dxf + d2s[4] * dyf + d2s[5]) + bias.y
                if (!Point(sx0, sy0).isIn(sr)) {
                    d += 4
                    continue
                }
                let pi = (sy0 - src.rect.min.y) * src.yStride + (sx0 - src.rect.min.x)
                let pj = (sy0 - src.rect.min.y) * src.cStride + (sx0 - src.rect.min.x)

                // This is an inline version of image/color/ycbcr.go's YCbCr.RGBA method.
                let pyy1 = Int64(src.y[pi]) * 0x10101
                let pcb1 = Int64(src.cb[pj]) - 128
                let pcr1 = Int64(src.cr[pj]) - 128
                var pr = (pyy1 + 91881 * pcr1) >> 8
                var pg = (pyy1 - 22554 * pcb1 - 46802 * pcr1) >> 8
                var pb = (pyy1 + 116130 * pcb1) >> 8
                if (pr < 0) {
                    pr = 0
                } else if (pr > 0xffff) {
                    pr = 0xffff
                }
                if (pg < 0) {
                    pg = 0
                } else if (pg > 0xffff) {
                    pg = 0xffff
                }
                if (pb < 0) {
                    pb = 0
                } else if (pb > 0xffff) {
                    pb = 0xffff
                }
                dst.pix[d + 0] = UInt8(pr >> 8)
                dst.pix[d + 1] = UInt8(pg >> 8)
                dst.pix[d + 2] = UInt8(pb >> 8)
                dst.pix[d + 3] = 0xff
                d += 4
            }
        }
    }

    func transform_RGBA_YCbCr422_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>, src: YCbCr,
        sr: Rectangle, bias: Point, opts: Options): Unit {
        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                let sx0 = Int64(d2s[0] * dxf + d2s[1] * dyf + d2s[2]) + bias.x
                let sy0 = Int64(d2s[3] * dxf + d2s[4] * dyf + d2s[5]) + bias.y
                if (!Point(sx0, sy0).isIn(sr)) {
                    d += 4
                    continue
                }
                let pi = (sy0 - src.rect.min.y) * src.yStride + (sx0 - src.rect.min.x)
                let pj = (sy0 - src.rect.min.y) * src.cStride + ((sx0) / 2 - src.rect.min.x / 2)

                // This is an inline version of image/color/ycbcr.go's YCbCr.RGBA method.
                let pyy1 = Int64(src.y[pi]) * 0x10101
                let pcb1 = Int64(src.cb[pj]) - 128
                let pcr1 = Int64(src.cr[pj]) - 128
                var pr = (pyy1 + 91881 * pcr1) >> 8
                var pg = (pyy1 - 22554 * pcb1 - 46802 * pcr1) >> 8
                var pb = (pyy1 + 116130 * pcb1) >> 8
                if (pr < 0) {
                    pr = 0
                } else if (pr > 0xffff) {
                    pr = 0xffff
                }
                if (pg < 0) {
                    pg = 0
                } else if (pg > 0xffff) {
                    pg = 0xffff
                }
                if (pb < 0) {
                    pb = 0
                } else if (pb > 0xffff) {
                    pb = 0xffff
                }
                dst.pix[d + 0] = UInt8(pr >> 8)
                dst.pix[d + 1] = UInt8(pg >> 8)
                dst.pix[d + 2] = UInt8(pb >> 8)
                dst.pix[d + 3] = 0xff
                d += 4
            }
        }
    }

    func transform_RGBA_YCbCr420_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>, src: YCbCr,
        sr: Rectangle, bias: Point, opts: Options): Unit {
        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                let sx0 = Int64(d2s[0] * dxf + d2s[1] * dyf + d2s[2]) + bias.x
                let sy0 = Int64(d2s[3] * dxf + d2s[4] * dyf + d2s[5]) + bias.y
                if (!Point(sx0, sy0).isIn(sr)) {
                    d += 4
                    continue
                }
                let pi = (sy0 - src.rect.min.y) * src.yStride + (sx0 - src.rect.min.x)
                let pj = ((sy0) / 2 - src.rect.min.y / 2) * src.cStride + ((sx0) / 2 - src.rect.min.x / 2)

                // This is an inline version of image/color/ycbcr.go's YCbCr.RGBA method.
                let pyy1 = Int64(src.y[pi]) * 0x10101
                let pcb1 = Int64(src.cb[pj]) - 128
                let pcr1 = Int64(src.cr[pj]) - 128
                var pr = (pyy1 + 91881 * pcr1) >> 8
                var pg = (pyy1 - 22554 * pcb1 - 46802 * pcr1) >> 8
                var pb = (pyy1 + 116130 * pcb1) >> 8
                if (pr < 0) {
                    pr = 0
                } else if (pr > 0xffff) {
                    pr = 0xffff
                }
                if (pg < 0) {
                    pg = 0
                } else if (pg > 0xffff) {
                    pg = 0xffff
                }
                if (pb < 0) {
                    pb = 0
                } else if (pb > 0xffff) {
                    pb = 0xffff
                }
                dst.pix[d + 0] = UInt8(pr >> 8)
                dst.pix[d + 1] = UInt8(pg >> 8)
                dst.pix[d + 2] = UInt8(pb >> 8)
                dst.pix[d + 3] = 0xff
                d += 4
            }
        }
    }

    func transform_RGBA_YCbCr440_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>, src: YCbCr,
        sr: Rectangle, bias: Point, opts: Options): Unit {
        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                let sx0 = Int64(d2s[0] * dxf + d2s[1] * dyf + d2s[2]) + bias.x
                let sy0 = Int64(d2s[3] * dxf + d2s[4] * dyf + d2s[5]) + bias.y
                if (!Point(sx0, sy0).isIn(sr)) {
                    d += 4
                    continue
                }
                let pi = (sy0 - src.rect.min.y) * src.yStride + (sx0 - src.rect.min.x)
                let pj = ((sy0) / 2 - src.rect.min.y / 2) * src.cStride + (sx0 - src.rect.min.x)

                // This is an inline version of image/color/ycbcr.go's YCbCr.RGBA method.
                let pyy1 = Int64(src.y[pi]) * 0x10101
                let pcb1 = Int64(src.cb[pj]) - 128
                let pcr1 = Int64(src.cr[pj]) - 128
                var pr = (pyy1 + 91881 * pcr1) >> 8
                var pg = (pyy1 - 22554 * pcb1 - 46802 * pcr1) >> 8
                var pb = (pyy1 + 116130 * pcb1) >> 8
                if (pr < 0) {
                    pr = 0
                } else if (pr > 0xffff) {
                    pr = 0xffff
                }
                if (pg < 0) {
                    pg = 0
                } else if (pg > 0xffff) {
                    pg = 0xffff
                }
                if (pb < 0) {
                    pb = 0
                } else if (pb > 0xffff) {
                    pb = 0xffff
                }
                dst.pix[d + 0] = UInt8(pr >> 8)
                dst.pix[d + 1] = UInt8(pg >> 8)
                dst.pix[d + 2] = UInt8(pb >> 8)
                dst.pix[d + 3] = 0xff
                d += 4
            }
        }
    }

    func transform_RGBA_Image_Over(dst: RGBA, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>, src: ImageI,
        sr: Rectangle, bias: Point, opts: Options): Unit {
        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                let sx0 = Int64(d2s[0] * dxf + d2s[1] * dyf + d2s[2]) + bias.x
                let sy0 = Int64(d2s[3] * dxf + d2s[4] * dyf + d2s[5]) + bias.y
                if (!Point(sx0, sy0).isIn(sr)) {
                    d += 4
                    continue
                }
                let (pr, pg, pb, pa) = src.at(sx0, sy0).rgba()
                let pa1 = (0xffff - pa) * 0x101
                dst.pix[d + 0] = UInt8((UInt32(dst.pix[d + 0]) * pa1 / 0xffff + pr) >> 8)
                dst.pix[d + 1] = UInt8((UInt32(dst.pix[d + 1]) * pa1 / 0xffff + pg) >> 8)
                dst.pix[d + 2] = UInt8((UInt32(dst.pix[d + 2]) * pa1 / 0xffff + pb) >> 8)
                dst.pix[d + 3] = UInt8((UInt32(dst.pix[d + 3]) * pa1 / 0xffff + pa) >> 8)
                d += 4
            }
        }
    }

    func transform_RGBA_Image_Src(dst: RGBA, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>, src: ImageI,
        sr: Rectangle, bias: Point, opts: Options): Unit {
        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            var d = (dr.min.y + Int64(dy) - dst.rect.min.y) * dst.stride + (dr.min.x + adr.min.x - dst.rect.min.x) * 4
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                let sx0 = Int64(d2s[0] * dxf + d2s[1] * dyf + d2s[2]) + bias.x
                let sy0 = Int64(d2s[3] * dxf + d2s[4] * dyf + d2s[5]) + bias.y
                if (!Point(sx0, sy0).isIn(sr)) {
                    d += 4
                    continue
                }
                let (pr, pg, pb, pa) = src.at(sx0, sy0).rgba()
                dst.pix[d + 0] = UInt8(pr >> 8)
                dst.pix[d + 1] = UInt8(pg >> 8)
                dst.pix[d + 2] = UInt8(pb >> 8)
                dst.pix[d + 3] = UInt8(pa >> 8)
                d += 4
            }
        }
    }

    func transform_Image_Image_Over(dst: ImageI, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>, src: ImageI,
        sr: Rectangle, bias: Point, opts: Options): Unit {
        let (srcMask, smp) = (opts.srcMask, opts.srcMaskP)
        let (dstMask, dmp) = (opts.dstMask, opts.dstMaskP)
        let dstColorRGBA64 = RGBA64C()
        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                let sx0 = Int64(d2s[0] * dxf + d2s[1] * dyf + d2s[2]) + bias.x
                let sy0 = Int64(d2s[3] * dxf + d2s[4] * dyf + d2s[5]) + bias.y
                if (!Point(sx0, sy0).isIn(sr)) {
                    continue
                }
                var (pr, pg, pb, pa) = src.at(sx0, sy0).rgba()
                if (!(srcMask is NilImage)) {
                    let (_, _, _, ma) = srcMask.at(smp.x + sx0, smp.y + sy0).rgba()
                    pr = pr * ma / 0xffff
                    pg = pg * ma / 0xffff
                    pb = pb * ma / 0xffff
                    pa = pa * ma / 0xffff
                }
                let (qr, qg, qb, qa) = dst.at(dr.min.x + Int64(dx), dr.min.y + Int64(dy)).rgba()
                if (!(dstMask is NilImage)) {
                    let (_, _, _, ma) = dstMask.at(dmp.x + dr.min.x + Int64(dx), dmp.y + dr.min.y + Int64(dy)).rgba()
                    pr = pr * ma / 0xffff
                    pg = pg * ma / 0xffff
                    pb = pb * ma / 0xffff
                    pa = pa * ma / 0xffff
                }
                let pa1 = 0xffff - pa
                dstColorRGBA64.r = UInt16(qr * pa1 / 0xffff + pr)
                dstColorRGBA64.g = UInt16(qg * pa1 / 0xffff + pg)
                dstColorRGBA64.b = UInt16(qb * pa1 / 0xffff + pb)
                dstColorRGBA64.a = UInt16(qa * pa1 / 0xffff + pa)
                dst.set(dr.min.x + Int64(dx), dr.min.y + Int64(dy), dstColorRGBA64)
            }
        }
    }

    func transform_Image_Image_Src(dst: ImageI, dr: Rectangle, adr: Rectangle, d2s: Array<Float64>, src: ImageI,
        sr: Rectangle, bias: Point, opts: Options): Unit {
        let (srcMask, smp) = (opts.srcMask, opts.srcMaskP)
        let (dstMask, dmp) = (opts.dstMask, opts.dstMaskP)
        let dstColorRGBA64 = RGBA64C()
        for (dy in adr.min.y..adr.max.y) {
            let dyf = Float64(dr.min.y + Int64(dy)) + 0.5
            for (dx in adr.min.x..adr.max.x) {
                let dxf = Float64(dr.min.x + Int64(dx)) + 0.5
                let sx0 = Int64(d2s[0] * dxf + d2s[1] * dyf + d2s[2]) + bias.x
                let sy0 = Int64(d2s[3] * dxf + d2s[4] * dyf + d2s[5]) + bias.y
                if (!Point(sx0, sy0).isIn(sr)) {
                    continue
                }
                var (pr, pg, pb, pa) = src.at(sx0, sy0).rgba()
                if (!(srcMask is NilImage)) {
                    let (_, _, _, ma) = srcMask.at(smp.x + sx0, smp.y + sy0).rgba()
                    pr = pr * ma / 0xffff
                    pg = pg * ma / 0xffff
                    pb = pb * ma / 0xffff
                    pa = pa * ma / 0xffff
                }
                if (!(dstMask is NilImage)) {
                    let (qr, qg, qb, qa) = dst.at(dr.min.x + Int64(dx), dr.min.y + Int64(dy)).rgba()
                    let (_, _, _, ma) = dstMask.at(dmp.x + dr.min.x + Int64(dx), dmp.y + dr.min.y + Int64(dy)).rgba()
                    pr = pr * ma / 0xffff
                    pg = pg * ma / 0xffff
                    pb = pb * ma / 0xffff
                    pa = pa * ma / 0xffff
                    let pa1 = 0xffff - ma
                    dstColorRGBA64.r = UInt16(qr * pa1 / 0xffff + pr)
                    dstColorRGBA64.g = UInt16(qg * pa1 / 0xffff + pg)
                    dstColorRGBA64.b = UInt16(qb * pa1 / 0xffff + pb)
                    dstColorRGBA64.a = UInt16(qa * pa1 / 0xffff + pa)
                    dst.set(dr.min.x + Int64(dx), dr.min.y + Int64(dy), dstColorRGBA64)
                } else {
                    dstColorRGBA64.r = UInt16(pr)
                    dstColorRGBA64.g = UInt16(pg)
                    dstColorRGBA64.b = UInt16(pb)
                    dstColorRGBA64.a = UInt16(pa)
                    dst.set(dr.min.x + Int64(dx), dr.min.y + Int64(dy), dstColorRGBA64)
                }
            }
        }
    }
}
