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
        let fsO = File("${path}/img-png-test0003-out.png", Create(true)) // 打开或创建输出文件
        if (fsO.canWrite()) {
            png.encode(fsO, pngImg) // 编码图片并保持至对应文件流，图片质量为50%
        }
        
        fsO.close()
        fsI.close()
    }
}
