// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

import std.io.*
from image import image4cj.color.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*
from image import jpeg.*
import std.collection.*


main() {
    let dst = Paletted(Rectangle(0, 0, 155, 155),Palette())
    let src = image.RGBA(Rectangle(20, 20, 80, 100))
    let (im,react) = drawer.draw(dst, Rectangle(Point(10,10),Point(74,74)), src, Point(0,0), Src)

    let dst2 = Paletted(Rectangle(60, 60, 155, 155),Palette())
    let src2 = image.Uniform(color.RGBAC(0, 0, 27, 55))
    let (im2,react2) = drawer.draw(dst2, Rectangle(Point(0,0),Point(20,20)), src2, Point(0,0), Src)

    if(
       im.bounds().toString() != "(0, 0) - (155, 155)"  ||
       react.toString() != "(30, 30) - (74, 74)"  ||
       im2.bounds().toString() != "(60, 60) - (155, 155)"  ||
       react2.toString() != "(0, 0) - (0, 0)"  ||
       !(Over != Src)
    ) {
        return -1
    }
    return 0
}
