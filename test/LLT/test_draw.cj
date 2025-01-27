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
    let f1 = FloydSteinbergClazz()
    let (image,react) = f1.drawer(RGBA64(),Rectangle(0,0,64,64),RGBA(),Point(64,64))

    let f2 = FloydSteinbergClazz()
    let dst = Paletted(Rectangle(0,0,64,64),Palette())
    let src = RGBA(Rectangle(0,0,64,64))
    let (image2,react2) = f2.drawer(dst, Rectangle(0,0,64,64), src, Point(64,64))
    
    let f3 = FloydSteinbergClazz()
    let dst3 = Paletted(Rectangle(20,20,64,64),Palette())
    let src3 = RGBA(Rectangle(0,0,14,14))
    let (image3,react3) = f3.drawer(dst3, Rectangle(30,30,24,24), src3, Point(24,24))

    if(
        image.bounds().toString() != "(0, 0) - (0, 0)" ||
        react.toString() != "(0, 0) - (0, 0)" ||
        image2.bounds().toString() != "(0, 0) - (64, 64)" ||
        react2.toString() != "(0, 0) - (0, 0)" ||
        image3.bounds().toString() != "(20, 20) - (64, 64)" ||
        react3.toString() != "(0, 0) - (0, 0)" 
    ){
        return -1
    }
    return 0
}
