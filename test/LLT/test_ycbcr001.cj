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
    let (a,b,c) = color.YCbCrToRGB(10,10,10)

    let y = color.YCbCr(10,10,10) 

    let n = color.NYCbCrA(y, 20)

    let (a1,b1,c1,d1) = color.RGBToCMYK(10,10,10)

    let (a2,b2,c2) = color.CMYKToRGB(10,10,10,10)

    if(
        a != 0 ||
        b != 134 ||
        c != 0 ||
        y.hashCode().toString() != "6144732651243094449" ||
        a1 != 0 ||
        b1 != 0 ||
        c1 != 0 ||
        d1 != 245 ||
        a2 != 236 ||
        b2 != 236 ||
        c2 != 236
    ) {
        return -1
    }
    return 0
}
