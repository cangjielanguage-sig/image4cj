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
    let fsI = File("${path}/img-jpeg-test0001.jpg", Open(true, true)) // 创建文件流
    if (fsI.canRead()) {
        let (images, str) = decodeFormat(fsI)
        fsI.close()
        
        if(str != "jpeg") {
            return -1
        }
        return 0
    }
    return 0
}