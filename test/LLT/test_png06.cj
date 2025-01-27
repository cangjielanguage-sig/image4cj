// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

import std.io.*
from image import image4cj.color.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*
from image import png.*
from image import png.zlib.*
import std.os.posix.*
import std.fs.*


main() {
    var path: String = getcwd()
    png.register()
    let fsO = File("${path}/png-out1.png", Create(true)) 
    if (fsO.canWrite()) {
        var alphaImage = image.Alpha(Rectangle(0, 0, 64, 64))
        for (y in 0..64) {
            for (x in 0..64) {
                alphaImage.setAlpha(x, y, color.AlphaC(127))
            }
        }
        png.encode(fsO, alphaImage)
        fsO.close()
    }
    
}
