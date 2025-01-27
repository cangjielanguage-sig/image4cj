import std.io.*
import std.fs.*
from image import image4cj.color.*
from image import image4cj.color.palette.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*
from image import image4cj.gif.*
from image import image4cj.gif.lzw.*

main() {
    let gifTest0001ImgSrc = "./test/gif/img-gif-test0001.gif"
    let gifTest0001ImgCopy = "./test/gif/img-gif-test0001-out-0.gif"
    let gifTest0001ImgFmt = "./test/gif/img-gif-test0001-out-1.gif"

    gif.register()

    // 读取原始文件
    var fsI = File(gifTest0001ImgSrc, OpenOption.Open(true, true))
    if (fsI.canRead()) {
        let gifImg = gif.decodeAll(fsI) // 以指定格式读取图片
        fsI.close()
        let fsO = File(gifTest0001ImgCopy, OpenOption.CreateOrTruncate(true))
        if (fsO.canWrite()) {
            gif.encodeAll(fsO, gifImg) // 复制图片
        }
        fsO.close()
    }

    // 读取复制后的图片
    fsI = File(gifTest0001ImgCopy, OpenOption.Open(true, true))
    if (fsI.canRead()) {
        let (gifImg, fmt) = image.decodeFormat(fsI) // 以格式解码方式读取图片
        fsI.close()
        println(fmt)
        let fsO = File(gifTest0001ImgFmt, OpenOption.CreateOrTruncate(true))
        if (fsO.canWrite()) {
            gif.encode(fsO, gifImg, None) // 复制副本
        }
        fsO.close()
    }

    // 读取复制后的副本
    fsI = File(gifTest0001ImgFmt, OpenOption.Open(true, true))
    if (fsI.canRead()) {
        let (config, fmt) = image.decodeFormatConfig(fsI) // 以格式配置形式获取图片信息
        fsI.close()
        println(config)
        println(fmt)
    }
}
