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
    image.YCbCr()
    image.YCbCr(YCbCrSubsampleRatio440)
    let src = image.YCbCr(Rectangle(0, 0, 10, 10), YCbCrSubsampleRatio440)
    src.rgba64At(0, 0)
    src.ycbcrAt(11, 11)
    src.subImage(Rectangle(0, 0, 0, 0))
    src.opaque()
    src.eq(src)
    src.getYCbCr()
    try {
        src.set(0, 0, color.GrayC(127))
    } catch (e: Exception) {}
    image.YCbCr(Rectangle(0, 0, 10, 10), YCbCrSubsampleRatio411).cOffset(0, 0)
    image.YCbCr(Rectangle(0, 0, 10, 10), YCbCrSubsampleRatio410).cOffset(0, 0)
    image.YCbCr(Rectangle(0, 0, 10, 10), YCbCrSubsampleRatio444).cOffset(0, 0)
    ()
}
