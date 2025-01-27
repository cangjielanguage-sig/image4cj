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
    image.NYCbCrA()
    image.NYCbCrA(YCbCrSubsampleRatio440)
    let src = image.NYCbCrA(Rectangle(0, 0, 10, 10), YCbCrSubsampleRatio440)
    src.at(0, 0)
    src.rgba64At(0, 0)
    src.nycbcrAt(0, 0)
    src.ycbcrAt(11, 11)
    src.aOffset(11, 11)
    src.subImage(Rectangle(0, 0, 0, 0))
    src.subImage(Rectangle(0, 0, 5, 5))
    src.opaque()
    src.eq(src)
    src.getNYCbCrA()
    ()
}
