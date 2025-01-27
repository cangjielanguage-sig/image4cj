// DEPENDENCE: img-gif-test0001.gif
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

import std.io.*
from image import image4cj.color.*
from image import image4cj.color.palette.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*
from image import image4cj.gif.*
from image import image4cj.gif.lzw.*
import std.os.posix.*
import std.fs.*

main() {
    var path: String = getcwd()
    let gifTest0001ImgSrc = "${path}/img-gif-test0001.gif"
    let gifTest0001ImgCopy = "${path}/img-gif-test0001-out-0.gif"
    let gifTest0001ImgFmt = "${path}/img-gif-test0001-out-1.gif"

    gif.register()

    // 读取原始文件
    var fsI = File(gifTest0001ImgSrc, Open(true, true))
    if (fsI.canRead()) {
        let gifImg = gif.decodeAll(fsI) // 以指定格式读取图片
        fsI.close()
        let fsO = File(gifTest0001ImgCopy, Create(true))
        if (fsO.canWrite()) {
            gif.encodeAll(fsO, gifImg) // 复制图片
        }
        fsO.close()
    }

    // 读取复制后的图片
    fsI = File(gifTest0001ImgCopy, Open(true, true))
    if (fsI.canRead()) {
        let (gifImg, fmt) = image.decodeFormat(fsI) // 以格式解码方式读取图片
        fsI.close()
        let fsO = File(gifTest0001ImgFmt, Create(true))
        if (fsO.canWrite()) {
            gif.encode(fsO, gifImg, None) // 复制副本
        }
        fsO.close()
    }

    // 读取复制后的副本
    fsI = File(gifTest0001ImgFmt, Open(true, true))
    if (fsI.canRead()) {
        let (config, fmt) = image.decodeFormatConfig(fsI) // 以格式配置形式获取图片信息
        fsI.close()
        if(config.toString() != "color-model: Palette width: 408, height: 230" || fmt != "gif") {
            return -1
        }   
    }
    return 0
}
