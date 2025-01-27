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
    let p1 = Point(10,20)
    let p2 = Point(20,10)
    let r1 = Rectangle(0,0,5,5)

    let n = NilPoint()

    if(
        (p1+p2).toString() != "(30, 30)" || 
        (p1-p2).toString() != "(-10, 10)" || 
        (p1*p2).toString() != "(200, 200)" || 
        (p1/p2).toString() != "(0, 2)" || 
        (p1%r1).toString() != "(0, 0)" || 
        (p1==p2) != false
    ) {
        return -1
    }
    return 0
}
