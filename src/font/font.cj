package image4cj.font

import std.io.*
import image4cj.math.fixed.*
import image4cj.drawer.*
import image4cj.internals.model.*

public interface Face <: Resource {
    func glyph(dot: Point26_6, r: Rune): (Rectangle, ImageI, Point, Int26_6, Bool)

    func glyphBounds(r: Rune): (Rectangle26_6, Int26_6, Bool)

    func glyphAdvance(r: Rune): (Int26_6, Bool)

    func kern(r0: Rune, r1: Rune): Int26_6

    func metrics(): Metrics
}

public struct Metrics {
    public let height: Int26_6
    public let ascent: Int26_6
    public let descent: Int26_6
    public let xHeight: Int26_6
    public let capHeight: Int26_6
    public let caretSlope: Point

    public init(
        height!: Int26_6 = 0,
        ascent!: Int26_6 = 0,
        descent!: Int26_6 = 0,
        xHeight!: Int26_6 = 0,
        capHeight!: Int26_6 = 0,
        caretSlope!: Point = Point()
    ) {
        this.height = height
        this.ascent = ascent
        this.descent = descent
        this.xHeight = xHeight
        this.capHeight = capHeight
        this.caretSlope = caretSlope
    }
}

public class Drawer {
    public var dst: ?ImageI
    public var src: ?Image
    public var face: Face
    public var dot: Point26_6

    public init(
        dst!: ?ImageI = None,
        src!: ?Image = None,
        face!: Face,
        dot!: Point26_6 = Point26_6(0, 0)
    ) {
        this.dst = dst
        this.src = src
        this.face = face
        this.dot = dot
    }

    public func drawString(str: String): Unit {
        var prevC = Int32(-1)
        for (c in str.toRuneArray()) {
            if (prevC >= 0) {
                this.dot.x += this.face.kern(Rune(prevC), c)
            }
            let (dr, mask, maskp, advance, _) = this.face.glyph(this.dot, c)
            if (!dr.empty()) {
                drawMask(this.dst.getOrThrow(), dr, this.src.getOrThrow(), Point(), mask, maskp, Over)
            }
            this.dot.x += advance
            prevC = Int32(UInt32(c))
        }
    }

    public func boundString(str: String): (Rectangle26_6, Int26_6) {
        let (bounds, advance) = boundString(this.face, str)
        let min = bounds.min.add(this.dot)
        let max = bounds.max.add(this.dot)
        return (Rectangle26_6(min, max), advance)
    }

    public func measureString(str: String): Int26_6 {
        return measureString(this.face, str)
    }
}

public func boundString(f: Face, str: String): (Rectangle26_6, Int26_6) {
    var prevC = Int32(-1)
    var bounds = Rectangle26_6(Point26_6(0, 0), Point26_6(0, 0))
    var advance = Int32(0)
    for (c in str.toRuneArray()) {
        if (prevC >= 0) {
            advance += f.kern(Rune(prevC), c)
        }
        let (b, a, _) = f.glyphBounds(c)
        if (!b.isEmpty()) {
            b.min.x += advance
            b.max.x += advance
            bounds = bounds.union(b)
        }
        advance += a
        prevC = Int32(UInt32(c))
    }
    return (bounds, advance)
}

public func measureString(f: Face, str: String): Int26_6 {
    var prevC = Int32(-1)
    var advance = Int32(0)
    for (c in str.toRuneArray()) {
        if (prevC >= 0) {
            advance += f.kern(Rune(prevC), c)
        }
        let (a, _) = f.glyphAdvance(c)
        advance += a
        prevC = Int32(UInt32(c))
    }
    return advance
}

public enum Hinting {
    | HintingNone
    | HintingVertical
    | HintingFull

    public prop code: Int8 {
        get() {
            match (this) {
                case HintingNone => 0
                case HintingVertical => 1
                case HintingFull => 2
            }
        }
    }

    public operator func ==(other: Hinting): Bool {
        return this.code == other.code
    }

    public operator func !=(other: Hinting): Bool {
        return this.code != other.code
    }
}

public enum Stretch {
    | StretchUltraCondensed
    | StretchExtraCondensed
    | StretchCondensed
    | StretchSemiCondensed
    | StretchNormal
    | StretchSemiExpanded
    | StretchExpanded
    | StretchExtraExpanded
    | StretchUltraExpanded

    public prop code: Int8 {
        get() {
            match (this) {
                case StretchUltraCondensed => -4
                case StretchExtraCondensed => -3
                case StretchCondensed => -2
                case StretchSemiCondensed => -1
                case StretchNormal => 0
                case StretchSemiExpanded => 1
                case StretchExpanded => 2
                case StretchExtraExpanded => 3
                case StretchUltraExpanded => 4
            }
        }
    }

    public operator func ==(other: Stretch): Bool {
        return this.code == other.code
    }

    public operator func !=(other: Stretch): Bool {
        return this.code != other.code
    }
}

public enum Style {
    | StyleNormal
    | StyleItalic
    | StyleOblique

    public prop code: Int8 {
        get() {
            match (this) {
                case StyleNormal => 0
                case StyleItalic => 1
                case StyleOblique => 2
            }
        }
    }

    public operator func ==(other: Style): Bool {
        return this.code == other.code
    }

    public operator func !=(other: Style): Bool {
        return this.code != other.code
    }
}

public enum Weight {
    | WeightThin // CSS font-weight value 100.
    | WeightExtraLight // CSS font-weight value 200.
    | WeightLight // CSS font-weight value 300.
    | WeightNormal // CSS font-weight value 400.
    | WeightMedium // CSS font-weight value 500.
    | WeightSemiBold // CSS font-weight value 600.
    | WeightBold // CSS font-weight value 700.
    | WeightExtraBold // CSS font-weight value 800.
    | WeightBlack // CSS font-weight value 900.

    public prop code: Int8 {
        get() {
            match (this) {
                case WeightThin => -3 // CSS font-weight value 100.
                case WeightExtraLight => -2 // CSS font-weight value 200.
                case WeightLight => -1 // CSS font-weight value 300.
                case WeightNormal => 0 // CSS font-weight value 400.
                case WeightMedium => 1 // CSS font-weight value 500.
                case WeightSemiBold => 2 // CSS font-weight value 600.
                case WeightBold => 3 // CSS font-weight value 700.
                case WeightExtraBold => 4 // CSS font-weight value 800.
                case WeightBlack => 5 // CSS font-weight value 900.
            }
        }
    }

    public operator func ==(other: Weight): Bool {
        return this.code == other.code
    }

    public operator func !=(other: Weight): Bool {
        return this.code != other.code
    }
}
