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
    var imgDst = drawer.contrast(imgSrc, 128)
    imgDst = drawer.contrast(imgSrc, 0)
}
