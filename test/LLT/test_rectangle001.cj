// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

import std.io.*
from image import image4cj.color.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*
from image import jpeg.*


main() {
    let r1 = Rectangle(20,30,20,10)
    let r2 = Rectangle(10,20,30,40)
    let p = Point(10,20)
    let r3 = Rectangle(20,30,40,50)
    let r4 = Rectangle(50,40,30,20)
    let r5 = Rectangle(40,30,20,10)
    let r6 = Rectangle(50,40,30,20)
    let r7 = Rectangle(40,30,40,30)
    let r8 = Rectangle(Point(10,40),Point(40,20))
    let r9 = Rectangle(Point(20,50),Point(50,50))
    let r10 = Rectangle(Point(50,50),Point(40,40))

    if(
        (r1+p).hashCode().toString() != "8695881651168065561" ||
        (r1-p).hashCode().toString() != "8695881651211432273" ||
        (r1==r2) != false ||
        r1.inset(100).hashCode().toString() != "8695881651167810572" ||
        r1.inset(1).hashCode().toString() != "8695881651167810572" ||
        r1.overlaps(r2) != false ||
        r1.isIn(r2) != true ||
        r1.canon().hashCode().toString() != "8695881651167810572" ||
        r2.canon().hashCode().toString() != "8695881651211381143" ||
        r2.at(7,8).hashCode().toString() != "7735153523587560939" ||
        r2.rgba64At(7,8).hashCode().toString() != "7900476628780356362" ||
        r2.bounds().hashCode().toString() != "8695881651211381143" ||
        r2.colorModel().toString() != "Alpha16" ||
        r3.inset(1).hashCode().toString() != "8695881651168099594" ||
        r4.union(r1).hashCode().toString() != "8695881651168066695" ||
        r4.union(r5).hashCode().toString() != "8695881651167809004" ||
        r6.union(r7).hashCode().toString() != "8695881651168066695" ||
        r8.overlaps(r9) != false ||
        r10.canon().hashCode().toString() != "8695881651168256545" ||
        r10.union(r9).hashCode().toString() != "8695881651168256545"
    ) {
        return -1
    }
    return 0
}
