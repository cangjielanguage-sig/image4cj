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
    let imgSrc = image.RGBA(Rectangle(0, 0, 10, 10))
    var imgDst = drawer.crop(imgSrc, 4, 4)
    imgDst = drawer.crop(imgSrc, 0, 0)
    imgDst = drawer.cropCircle(imgSrc)
    imgDst = drawer.cropCircle(imgSrc, cropRadius: 4)
    imgDst = drawer.cropCircle(imgSrc, cropRadius: 0)
    imgDst = drawer.cropRoundedCorner(imgSrc, 4)
    imgDst = drawer.cropRoundedCorner(imgSrc, 0)
}
