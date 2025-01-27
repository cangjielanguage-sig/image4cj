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
    color.YCbCr().toString()
    color.NYCbCrA().toString()
    color.NYCbCrA().hashCode()
    color.CMYK().hashCode()
    color.CMYK().toString()

    nYCbCrAModel(color.NYCbCrA())
    nYCbCrAModel(color.YCbCr())
    nYCbCrAModel(color.RGBAC(127, 127, 127, 127))

    RGBToCMYK(255, 127, 64)

    0
}
