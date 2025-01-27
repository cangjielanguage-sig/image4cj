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
    let imgSrc = image.RGBA(Rectangle(0, 0, 4, 4))
    var imgDst = drawer.sharpen(imgSrc, 0)
    imgDst = drawer.sharpen(imgSrc, 128)
    for (i in 0..imgSrc.pix.size) {
        imgSrc.pix[i] = 255
    }
    imgDst = drawer.sharpen(imgSrc, 1, sharpenThreshold: 0)
    try {
        let filter: SharpenFilter = [[1, 2, 1]]
        imgDst = drawer.sharpen(imgSrc, 128, filter: filter)
    } catch (e: Exception) {}
    try {
        let filter: SharpenFilter = [[1, 2, 1, 1], [2, 4, 2], [1, 2, 1], [1, 2, 1]]
        imgDst = drawer.sharpen(imgSrc, 128, filter: filter)
    } catch (e: Exception) {}
    try {
        let filter: SharpenFilter = [[1, 2, 1], [2, 4, 2, 1], [1, 2, 1, 1], [1, 2, 1, 1]]
        imgDst = drawer.sharpen(imgSrc, 128, filter: filter)
    } catch (e: Exception) {}
    try {
        let filter: SharpenFilter = [[1, 2, 1, 1, 1], [1, 2, 1, 1, 1], [1, 2, 1, 1, 1], [1, 2, 1, 1, 1], [1, 2, 1, 1, 1]]
        imgDst = drawer.sharpen(imgSrc, 128, filter: filter)
    } catch (e: Exception) {}
    try {
        let filter: SharpenFilter = [[1, 2, 1, 1, 1], [1, 2, 1, 1, 1], [1, 2, 1, 1, 1]]
        imgDst = drawer.sharpen(imgSrc, 128, filter: filter)
    } catch (e: Exception) {}
}
