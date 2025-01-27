// DEPENDENCE: img-png-test0001.png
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
    png.register() // 添加PNG模块
    let fsI = File("${path}/img-png-test0001.png", Open(true, true)) // 创建文件流
    if (fsI.canRead()) {
        let pngImg = png.decode(fsI) // 解码图片
        fsI.close()
        let (r, g, b, a) = pngImg.at(0, 0).rgba() // 获取 x=0, y=0 像素的颜色
        println("r=${r} g=${g} b=${b} a=${a}")
        if(
            r != 0 ||
            g != 0 ||
            b != 0 ||
            a != 0 
        ) {
            return -1
        }
    }
    return 0
}
