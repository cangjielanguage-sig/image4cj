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
    let (im,react) = drawer.draw(dst, Rectangle(Point(10,10),Point(74,74)), src, Point(0,0), Over)

    let dst2 = RGBA(Rectangle(0, 0, 155, 155))
    let src2 = image.RGBA(Rectangle(20, 20, 80, 100))
    let (im2,react2) = drawer.draw(dst2, Rectangle(Point(10,10),Point(74,74)), src2, Point(0,0), Over)

    let dst3 = RGBA(Rectangle(0, 0, 155, 155))
    let src3 = image.RGBA(Rectangle(20, 20, 80, 100))
    let r3 = Rectangle(Point(10,10),Point(74,74))
    let (im3,react3) = drawer.draw(dst3, r3, src3, Point(0,0), Src)

    let dst4 = RGBA(Rectangle(0, 0, 155, 155))
    let src4 = image.NRGBA(Rectangle(20, 20, 80, 100))
    let (im4,react4) = drawer.draw(dst4, Rectangle(Point(10,10),Point(74,74)), src4, Point(0,0), Over)

    let dst5 = RGBA(Rectangle(0, 0, 155, 155))
    let src5 = image.NRGBA(Rectangle(20, 20, 80, 100))
    let r5 = Rectangle(Point(10,10),Point(74,74))
    let (im5,react5) = drawer.draw(dst5, r5, src5, Point(0,0), Src)

    let dst6 = RGBA(Rectangle(0, 0, 155, 155))
    let src6 = image.YCbCr(Rectangle(0, 0, 64, 64),YCbCrSubsampleRatio444)
    let (im6,react6) = drawer.draw(dst6, Rectangle(Point(10,10),Point(74,74)), src6, Point(0,0), Over)

    let dst7 = RGBA(Rectangle(0, 0, 155, 155))
    let src7 = image.YCbCr(Rectangle(0, 0, 64, 64),YCbCrSubsampleRatio444)
    let r7 = Rectangle(Point(10,10),Point(74,74))
    let (im7,react7) = drawer.draw(dst7, r7, src7, Point(0,0), Src)

    let dst8 = RGBA(Rectangle(0, 0, 155, 155))
    let src8 = image.Gray(Rectangle(20, 20, 80, 100))
    let (im8,react8) = drawer.draw(dst8, Rectangle(Point(10,10), Point(74,74)), src8, Point(0,0), Over)

    let dst9 = RGBA(Rectangle(0, 0, 155, 155))
    let src9 = image.Gray(Rectangle(20, 20, 80, 100))
    let r9 = Rectangle(Point(10,10),Point(44,44))
    let (im9,react9) = drawer.draw(dst9, r9, src9, Point(10,10), Src)

    let dst10 = RGBA(Rectangle(0, 0, 155, 155))
    let src10 = image.Uniform(color.RGBAC(127, 127, 127, 255))
    let (im10,react10) = drawer.draw(dst10, Rectangle(Point(10,10),Point(74,74)), src10, Point(0,0), Over)

    let dst20 = RGBA(Rectangle(0, 0, 155, 155))
    let src20 = image.Uniform(color.RGBAC(127, 127, 127, 250))
    let (im20,react20) = drawer.draw(dst20, Rectangle(Point(10,10),Point(74,74)), src20, Point(0,0), Over)

    let dst11 = RGBA(Rectangle(0, 0, 155, 155))
    let src11 = image.Uniform(color.RGBAC(127, 127, 127, 255))
    let r11 = Rectangle(Point(10,10),Point(74,74))
    let (im11,react11) = drawer.draw(dst11, r11, src11, Point(0,0), Src)

    let dst12 = RGBA(Rectangle(0, 0, 155, 155))
    let src12 = image.CMYK(Rectangle(20, 20, 80, 100))
    let (im12,react12) = drawer.draw(dst12, Rectangle(Point(10,10),Point(74,74)), src12, Point(0,0), Over)

    let dst13 = RGBA(Rectangle(0, 0, 155, 155))
    let src13 = image.CMYK(Rectangle(20, 20, 20, 20))
    let r13 = Rectangle(Point(10,10),Point(74,74))
    let (im13,react13) = drawer.draw(dst13, r13, src13, Point(0,0), Src)

    if(
        im.bounds().toString() != "(0, 0) - (155, 155)" ||
        react.toString() != "(30, 30) - (74, 74)" ||
        im2.bounds().toString() != "(0, 0) - (155, 155)" ||
        react2.toString() != "(30, 30) - (74, 74)" ||
        im3.bounds().toString() != "(0, 0) - (155, 155)" ||
        react3.toString() != "(30, 30) - (74, 74)" ||
        im4.bounds().toString() != "(0, 0) - (155, 155)" ||
        react4.toString() != "(30, 30) - (74, 74)" ||
        im5.bounds().toString() != "(0, 0) - (155, 155)" ||
        react5.toString() != "(30, 30) - (74, 74)" ||
        im6.bounds().toString() != "(0, 0) - (155, 155)" ||
        react6.toString() != "(10, 10) - (74, 74)" ||
        im7.bounds().toString() != "(0, 0) - (155, 155)" ||
        react7.toString() != "(10, 10) - (74, 74)" ||
        im8.bounds().toString() != "(0, 0) - (155, 155)" ||
        react8.toString() != "(30, 30) - (74, 74)" ||
        im9.bounds().toString() != "(0, 0) - (155, 155)" ||
        react9.toString() != "(20, 20) - (44, 44)" ||
        im10.bounds().toString() != "(0, 0) - (155, 155)" ||
        react11.toString() != "(10, 10) - (74, 74)" ||
        im20.bounds().toString() != "(0, 0) - (155, 155)" ||
        react20.toString() != "(10, 10) - (74, 74)" ||
        im11.bounds().toString() != "(0, 0) - (155, 155)" ||
        react11.toString() != "(10, 10) - (74, 74)" ||
        im12.bounds().toString() != "(0, 0) - (155, 155)" ||
        react12.toString() != "(30, 30) - (74, 74)" ||
        im13.bounds().toString() != "(0, 0) - (155, 155)" ||
        react13.toString() != "(0, 0) - (0, 0)"
    ) {
        return -1
    }
    return 0
}
