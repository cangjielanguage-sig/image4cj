package image4cj.math.fixed

public interface I<T> {
    func floor(): Int32

    func round(): Int32

    func ceil(): Int32

    func mul(y: T): T

    func string(): String
}

public type Int26_6 = Int32

extend Int26_6 <: I<Int26_6> {
    public func floor(): Int32 {
        return Int32((this + 0x00) >> 6)
    }

    public func round(): Int32 {
        return Int32((this + 0x20) >> 6)
    }

    public func ceil(): Int32 {
        return Int32((this + 0x3f) >> 6)
    }

    public func mul(y: Int26_6): Int26_6 {
        return Int32((Int64(this) * Int64(y) + (1 << 5)) >> 6)
    }

    public func string(): String {
        const (shift, mask): (Int32, Int32) = (6, (1 << 6) - 1)
        var x = this
        if (x >= 0) {
            return "${x>>shift}:${x&mask}"
        }
        x = -x
        if (x >= 0) {
            return "-${x>>shift}:${x&mask}"
        }
        return "-33554432:00" // The minimum value is -(1<<25).
    }
}

public type Int52_12 = Int64

extend Int52_12 <: I<Int52_12> {
    public func floor(): Int32 {
        return Int32((this + 0x000) >> 12)
    }

    public func round(): Int32 {
        return Int32((this + 0x800) >> 12)
    }

    public func ceil(): Int32 {
        return Int32((this + 0xfff) >> 12)
    }

    public func mul(y: Int52_12): Int52_12 {
        const (M, N) = (52, 12)
        let (lo, hi) = muli64(Int64(this), Int64(y))
        var ret = Int64(hi << M) | Int64(lo >> N)
        ret += Int64(lo >> (N - 1)) & 1 // Round to nearest, instead of rounding down.
        return ret
    }

    public func string(): String {
        const (shift, mask): (Int64, Int64) = (12, (1 << 12) - 1)
        var x = this
        if (x >= 0) {
            return "${x>>shift}:${x&mask}"
        }
        x = -x
        if (x >= 0) {
            return "-${x>>shift}:${x&mask}"
        }
        return "-2251799813685248:0000" // The minimum value is -(1<<51).
    }
}

func muli64(u: Int64, v: Int64): (UInt64, UInt64) {
    const (s, mask) = (32, (1 << 32) - 1)

    let u1 = UInt64(u >> s)
    let u0 = UInt64(u & mask)
    let v1 = UInt64(v >> s)
    let v0 = UInt64(v & mask)

    let w0 = u0 * v0
    let t = (u1 * v0) + (w0 >> s)
    var w1 = t & UInt64(mask)
    let w2 = UInt64(Int64(t) >> s)
    w1 += u0 * v1
    return (UInt64(u) * UInt64(v), u1 * v1 + w2 + UInt64(Int64(w1) >> s))
}

public class Point26_6 {
    public var x: Int26_6
    public var y: Int26_6

    public init(x: Int32, y: Int32) {
        this.x = x
        this.y = y
    }

    public func add(q: Point26_6): Point26_6 {
        return Point26_6(this.x + q.x, this.y + q.y)
    }

    public func sub(q: Point26_6): Point26_6 {
        return Point26_6(this.x - q.x, this.y - q.y)
    }

    public func mul(k: Int26_6): Point26_6 {
        return Point26_6(this.x * k / 64, this.y * k / 64)
    }

    public func div(k: Int26_6): Point26_6 {
        return Point26_6(this.x * 64 / k, this.y * 64 / k)
    }

    public func include(r: Rectangle52_12): Bool {
        return r.min.x <= Int64(this.x) && Int64(this.x) < r.max.x && r.min.y <= Int64(this.y) && Int64(this.y) < r.max.
            y
    }
}

public class Point52_12 {
    public var x: Int52_12
    public var y: Int52_12

    public init(x: Int64, y: Int64) {
        this.x = x
        this.y = y
    }

    public func add(q: Point52_12): Point52_12 {
        return Point52_12(this.x + q.x, this.y + q.y)
    }

    public func sub(q: Point52_12): Point52_12 {
        return Point52_12(this.x - q.x, this.y - q.y)
    }

    public func mul(k: Int52_12): Point52_12 {
        return Point52_12(this.x * k / 4096, this.y * k / 4096)
    }

    public func div(k: Int52_12): Point52_12 {
        return Point52_12(this.x * 4096 / k, this.y * 4096 / k)
    }

    public func include(r: Rectangle52_12): Bool {
        return r.min.x <= this.x && this.x < r.max.x && r.min.y <= this.y && this.y < r.max.y
    }
}

public class Rectangle26_6 {
    public let min: Point26_6
    public let max: Point26_6

    public init(min: Point26_6, max: Point26_6) {
        this.min = min
        this.max = max
    }

    public func add(p: Point26_6): Rectangle26_6 {
        return Rectangle26_6(
            Point26_6(this.min.x + p.x, this.min.y + p.y),
            Point26_6(this.max.x + p.x, this.max.y + p.y)
        )
    }

    public func sub(p: Point26_6): Rectangle26_6 {
        return Rectangle26_6(
            Point26_6(this.min.x - p.x, this.min.y - p.y),
            Point26_6(this.max.x - p.x, this.max.y - p.y)
        )
    }

    public func intersect(s: Rectangle26_6): Rectangle26_6 {
        if (this.min.x < s.min.x) {
            this.min.x = s.min.x
        }
        if (this.min.y < s.min.y) {
            this.min.y = s.min.y
        }
        if (this.max.x > s.max.x) {
            this.max.x = s.max.x
        }
        if (this.max.y > s.max.y) {
            this.max.y = s.max.y
        }
        if (this.isEmpty()) {
            return Rectangle26_6(Point26_6(0, 0), Point26_6(0, 0))
        }
        return this
    }

    public func union(s: Rectangle26_6): Rectangle26_6 {
        if (this.isEmpty()) {
            return s
        }
        if (s.isEmpty()) {
            return this
        }
        if (this.min.x > s.min.x) {
            this.min.x = s.min.x
        }
        if (this.min.y > s.min.y) {
            this.min.y = s.min.y
        }
        if (this.max.x < s.max.x) {
            this.max.x = s.max.x
        }
        if (this.max.y < s.max.y) {
            this.max.y = s.max.y
        }
        return this
    }

    public func isEmpty(): Bool {
        return this.min.x >= this.max.x || this.min.y >= this.max.y
    }

    public func include(s: Rectangle26_6): Bool {
        if (this.isEmpty()) {
            return true
        }
        // Note that r.Max is an exclusive bound for r, so that r.In(s)
        // does not require that r.Max.In(s).
        return s.min.x <= this.min.x && this.max.x <= s.max.x && s.min.y <= this.min.y && this.max.y <= s.max.y
    }
}

public class Rectangle52_12 {
    public let min: Point52_12
    public let max: Point52_12

    public init(min: Point52_12, max: Point52_12) {
        this.min = min
        this.max = max
    }

    public func add(p: Point52_12): Rectangle52_12 {
        return Rectangle52_12(
            Point52_12(this.min.x + p.x, this.min.y + p.y),
            Point52_12(this.max.x + p.x, this.max.y + p.y)
        )
    }

    public func sub(p: Point52_12): Rectangle52_12 {
        return Rectangle52_12(
            Point52_12(this.min.x - p.x, this.min.y - p.y),
            Point52_12(this.max.x - p.x, this.max.y - p.y)
        )
    }

    public func intersect(s: Rectangle52_12): Rectangle52_12 {
        if (this.min.x < s.min.x) {
            this.min.x = s.min.x
        }
        if (this.min.y < s.min.y) {
            this.min.y = s.min.y
        }
        if (this.max.x > s.max.x) {
            this.max.x = s.max.x
        }
        if (this.max.y > s.max.y) {
            this.max.y = s.max.y
        }
        if (this.isEmpty()) {
            return Rectangle52_12(Point52_12(0, 0), Point52_12(0, 0))
        }
        return this
    }

    public func union(s: Rectangle52_12): Rectangle52_12 {
        if (this.isEmpty()) {
            return s
        }
        if (s.isEmpty()) {
            return this
        }
        if (this.min.x > s.min.x) {
            this.min.x = s.min.x
        }
        if (this.min.y > s.min.y) {
            this.min.y = s.min.y
        }
        if (this.max.x < s.max.x) {
            this.max.x = s.max.x
        }
        if (this.max.y < s.max.y) {
            this.max.y = s.max.y
        }
        return this
    }

    public func isEmpty(): Bool {
        return this.min.x >= this.max.x || this.min.y >= this.max.y
    }

    public func include(s: Rectangle52_12): Bool {
        if (this.isEmpty()) {
            return true
        }
        // Note that r.Max is an exclusive bound for r, so that r.In(s)
        // does not require that r.Max.In(s).
        return s.min.x <= this.min.x && this.max.x <= s.max.x && s.min.y <= this.min.y && this.max.y <= s.max.y
    }
}
