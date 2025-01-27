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
    drawer.drawMask(
        image.Paletted(Rectangle(0, 0, 10, 10), Palette(10, {_ => color.RGBAC(127, 127, 127, 127)})),
        Rectangle(0, 0, 10, 10),
        image.RGBA(Rectangle(0, 0, 10, 10)),
        Point(),
        NilImage(),
        Point(),
        Op.Src
    )
    drawer.drawMask(
        image.Paletted(Rectangle(0, 0, 10, 10), Palette(10, {_ => color.RGBAC(127, 127, 127, 127)})),
        Rectangle(0, 0, 10, 10),
        image.NRGBA(Rectangle(0, 0, 10, 10)),
        Point(),
        NilImage(),
        Point(),
        Op.Src
    )
    drawer.drawMask(
        image.Paletted(Rectangle(0, 0, 10, 10), Palette(10, {_ => color.RGBAC(127, 127, 127, 127)})),
        Rectangle(0, 0, 10, 10),
        image.YCbCr(Rectangle(0, 0, 10, 10), YCbCrSubsampleRatio440),
        Point(),
        NilImage(),
        Point(),
        Op.Src
    )
    FloydSteinberg.drawer(
        image.Paletted(Rectangle(0, 0, 10, 10), Palette(10, {_ => color.RGBAC(127, 127, 127, 127)})),
        Rectangle(0, 0, 10, 10),
        image.YCbCr(Rectangle(0, 0, 10, 10), YCbCrSubsampleRatio440),
        Point()
    )
    try {
        FloydSteinberg.drawer(
            image.RGBA(Rectangle(0, 0, 10, 10)),
            Rectangle(0, 0, 10, 10),
            image.YCbCr(Rectangle(0, 0, 10, 10), YCbCrSubsampleRatio440),
            Point()
        )
        ()
    } catch (e: Exception) {}
    ()
}
