// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

import std.io.*
from image import image4cj.color.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*
from image import jpeg.*
import std.os.posix.*
import std.fs.*

main() {
    var path: String = getcwd()
    jpeg.register()

    let fsO = File("${path}/out1.jpg", Create(true))

    var grayImage = image.Gray(Rectangle(0, 0, 64, 64))
    for (y in 0..64) {
        for (x in 0..64) {
            grayImage.setGray(x, y, color.GrayC(127))
        }
    }
    jpeg.encode(fsO, grayImage , None)
    fsO.close()
}
