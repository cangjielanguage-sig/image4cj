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
    color.nilColor.toString()
    color.RGBAC().toString()
    color.RGBA64C().toString()
    color.NRGBAC().toString()
    color.NRGBA64C().toString()
    color.AlphaC().toString()
    color.Alpha16C().toString()
    color.GrayC().toString()
    color.Gray16C().toString()

    nrgba64Model(color.RGBAC(0, 0, 0, 127))

    let palette = color.Palette(4, {_ => color.RGBAC(1<<n, 2<<n, 3<<n, 127)})
    palette.convert(color.GrayC(127))
    let c = palette[0..1]
    palette.append(color.GrayC(127))
    palette.appendAll([color.GrayC(127)])

    0
}
