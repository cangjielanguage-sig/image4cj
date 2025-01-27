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
    let pngTest0001ImgSrc = "${path}/img-png-test0001.png"
    let pngTest0001ImgCopy = "${path}/img-png-test0001-out-0.png"
    let pngTest0001ImgFmt = "${path}/img-png-test0001-out-1.png"

    // 删除缓存内容
    try {
        File.delete(pngTest0001ImgCopy)
    } catch (e: Exception) {}
    try {
        File.delete(pngTest0001ImgFmt)
    } catch (e: Exception) {}
    png.register()

    // 读取原始文件
    var fsI = File(pngTest0001ImgSrc, Open(true, true))
    if (fsI.canRead()) {
        let pngImg = png.decode(fsI) // 以指定格式读取图片
        fsI.close()
        let fsO = File(pngTest0001ImgCopy, Create(true))
        if (fsO.canWrite()) {
            png.encode(fsO, pngImg) // 复制图片
        }
        fsO.close()
    }

    // 读取复制后的图片
    fsI = File(pngTest0001ImgCopy, Open(true, true))
    if (fsI.canRead()) {
        let (pngImg, fmt) = image.decodeFormat(fsI) // 以格式解码方式读取图片
        fsI.close()
        let fsO = File(pngTest0001ImgFmt, Create(true))
        if (fsO.canWrite()) {
            png.encode(fsO, pngImg) // 复制副本
        }
        fsO.close()
    }

    // 读取复制后的副本
    fsI = File(pngTest0001ImgFmt, Open(true, true))
    if (fsI.canRead()) {
        let (config, fmt) = image.decodeFormatConfig(fsI) // 以格式配置形式获取图片信息
        fsI.close()

        if(
          config.toString() != "color-model: NRGBA width: 273, height: 136"  ||
          fmt != "png"
        ) {
            return -1
        }
    }
    return 0
}
