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
    let pngTest0001ImgWrite = "${path}/img-png-test0001-out-2.png"
    //try {
    //    FileInfo(pngTest0001ImgWrite).delete()
    //} catch (e: Exception) {}
    var fsO = File(pngTest0001ImgWrite, Create(true))
    if (fsO.canWrite()) {
        let bounds = Rectangle(0, 0, 128, 128)
        let pngImg = image.RGBA(bounds)
        let ratio = 256 / 128
        for (y in 0..bounds.max.y) {
            for (x in 0..bounds.max.x) {
                pngImg.setRGBA(
                    x,
                    y,
                    color.RGBAC(
                        UInt8(ratio * x),
                        UInt8(x * y),
                        UInt8(ratio * y),
                        if (x >= y) {
                            255
                        } else {
                            127
                        }
                    )
                )
            }
        }
        png.encode(fsO, pngImg)
        fsO.close()
    }
    var fsI = File(pngTest0001ImgWrite, Open(true, true))
    if (fsI.canRead()) {
        let pngImg = png.decode(fsI) // 以指定格式读取图片
        fsI.close()
    }
}
