// DEPENDENCE: img-jpeg-test0001.jpg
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
    jpeg.register() // 添加 JPEG 模块
    let fsI = File("${path}/img-jpeg-test0001.jpg", Open(true, true))
    if (fsI.canRead()) {
        let (imageconfig, strc) = image.decodeFormatConfig(fsI)
        fsI.close()

        if(strc != "jpeg" || imageconfig.toString() != "color-model: YcbCr width: 300, height: 300") {
            return -1
        }
        return 0
    }
    return 0
}