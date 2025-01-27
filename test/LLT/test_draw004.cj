// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
import std.io.*
from image import image4cj.color.*
from image import image4cj.color.palette.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*

main() {
    var imgDst: ImageI = image.RGBA(Rectangle(0, 0, 10, 10))
    drawer.drawMask(
        imgDst,
        Rectangle(0, 0, 5, 5),
        image.CMYK(Rectangle(0, 0, 10, 10)),
        Point(),
        NilImage(),
        Point(),
        Op.Src
    )
    drawer.drawMask(
        imgDst,
        Rectangle(0, 0, 5, 5),
        image.Uniform(color.RGBAC(127, 127, 127, 127)),
        Point(),
        image.Alpha(Rectangle(0, 0, 10, 10)),
        Point(3, 3),
        Op.Over
    )
    drawer.drawMask(
        imgDst,
        Rectangle(0, 0, 5, 5),
        image.Uniform(color.RGBAC(127, 127, 127, 127)),
        Point(),
        image.Alpha(Rectangle(0, 0, 10, 10)),
        Point(3, 3),
        Op.Src
    )
    let imgMask = image.Alpha(Rectangle(0, 0, 10, 10))
    for (i in 0..imgMask.pix.size) {
        imgMask.pix[i] = 127
    }
    drawer.drawMask(
        imgDst,
        Rectangle(0, 0, 5, 5),
        image.Uniform(color.RGBAC(127, 127, 127, 127)),
        Point(),
        imgMask,
        Point(3, 3),
        Op.Over
    )
    drawer.drawMask(
        imgDst,
        Rectangle(0, 0, 5, 5),
        image.Uniform(color.RGBAC(127, 127, 127, 127)),
        Point(),
        imgMask,
        Point(3, 3),
        Op.Src
    )
    drawer.drawMask(
        image.Paletted(Rectangle(0, 0, 100, 100), Palette(10000, {_ => color.RGBAC(127, 127, 127, 127)})),
        Rectangle(0, 0, 5, 5),
        image.Uniform(color.RGBAC(127, 127, 127, 127)),
        Point(),
        NilImage(),
        Point(),
        Op.Src
    )
    drawer.drawMask(
        image.Paletted(Rectangle(0, 0, 100, 100), Palette(10000, {_ => color.RGBAC(127, 127, 127, 127)})),
        Rectangle(0, 0, 5, 5),
        image.Uniform(color.RGBAC(127, 127, 127, 127)),
        Point(),
        NilImage(),
        Point(),
        Op.Over
    )
    imgDst = image.Gray(Rectangle(0, 0, 10, 10))
    drawer.drawMask(
        imgDst,
        Rectangle(0, 0, 10, 10),
        imgDst,
        Point(1, 1),
        image.RGBA(Rectangle(0, 0, 8, 8)),
        Point(),
        Op.Src
    )
    drawer.drawMask(
        imgDst,
        Rectangle(0, 0, 10, 10),
        imgDst,
        Point(1, 1),
        image.RGBA(Rectangle(0, 0, 8, 8)),
        Point(),
        Op.Over
    )
    imgDst = image.Alpha(Rectangle(0, 0, 10, 10))
    drawer.drawMask(
        imgDst,
        Rectangle(0, 0, 10, 10),
        imgDst,
        Point(),
        imgDst,
        Point(),
        Op.Src
    )
    drawer.drawMask(
        imgDst,
        Rectangle(0, 0, 10, 10),
        imgDst,
        Point(),
        imgDst,
        Point(),
        Op.Over
    )
    drawer.drawMask(
        image.Paletted(Rectangle(0, 0, 100, 100), Palette(10000, {_ => color.RGBAC(127, 127, 127, 127)})),
        Rectangle(0, 0, 10, 10),
        image.Paletted(Rectangle(0, 0, 100, 100), Palette(10000, {_ => color.RGBAC(127, 127, 127, 127)})),
        Point(),
        image.Paletted(Rectangle(0, 0, 100, 100), Palette(10000, {_ => color.RGBAC(127, 127, 127, 127)})),
        Point(),
        Op.Src
    )
    drawer.drawMask(
        image.Paletted(Rectangle(0, 0, 100, 100), Palette(10000, {_ => color.RGBAC(127, 127, 127, 127)})),
        Rectangle(0, 0, 10, 10),
        image.Paletted(Rectangle(0, 0, 100, 100), Palette(10000, {_ => color.RGBAC(127, 127, 127, 127)})),
        Point(),
        image.Paletted(Rectangle(0, 0, 100, 100), Palette(10000, {_ => color.RGBAC(127, 127, 127, 127)})),
        Point(),
        Op.Over
    )
    ()
}
