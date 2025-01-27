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

@OverflowWrapping
main() {
    var path: String = getcwd()
    png.register()
    var psrc = "${path}/png-out1.png"
    let fsO = File(psrc, Create(true)) 
    if (fsO.canWrite()) {
        var palettedImage = image.Paletted(Rectangle(0, 0, 64, 64),color.Palette(64))
        for (y in 0..64) {
            for (x in 0..64) {
                palettedImage.setRGBA64(x, y, color.RGBA64C(0,0,0,127))
            }
        }
        png.encode(fsO, palettedImage)
        fsO.close()
    }

    //var fsI = File(psrc)
    //if (fsI.canRead()) {
    //    let pngImg = png.decode(fsI) // 以指定格式读取图片
    //    fsI.close()
    //}
    
    return 0
}
