import std.io.*
import std.fs.*
from image import image4cj.color.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*
from image import png.*
from image import png.zlib.*

@OverflowWrapping
main() {
    let pngTest0001ImgSrc = "./test/png/img-png-test0001.png"
    let pngTest0001ImgCopy = "./test/png/img-png-test0001-out-0.png"
    let pngTest0001ImgFmt = "./test/png/img-png-test0001-out-1.png"

    png.register()

    // 读取原始文件
    var fsI = File(pngTest0001ImgSrc, OpenOption.Open(true, true))
    if (fsI.canRead()) {
        let pngImg = png.decode(fsI) // 以指定格式读取图片
        fsI.close()
        let fsO = File(pngTest0001ImgCopy, OpenOption.CreateOrTruncate(true))
        if (fsO.canWrite()) {
            png.encode(fsO, pngImg) // 复制图片
        }
        fsO.close()
    }

    // 读取复制后的图片
    fsI = File(pngTest0001ImgCopy, OpenOption.Open(true, true))
    if (fsI.canRead()) {
        let (pngImg, fmt) = image.decodeFormat(fsI) // 以格式解码方式读取图片
        fsI.close()
        println(fmt)
        let fsO = File(pngTest0001ImgFmt, OpenOption.CreateOrTruncate(true))
        if (fsO.canWrite()) {
            png.encode(fsO, pngImg) // 复制副本
        }
        fsO.close()
    }

    // 读取复制后的副本
    fsI = File(pngTest0001ImgFmt, OpenOption.Open(true, true))
    if (fsI.canRead()) {
        let (config, fmt) = image.decodeFormatConfig(fsI) // 以格式配置形式获取图片信息
        fsI.close()
        println(config)
        println(fmt)
    }

    // 写入自定义图片
    let pngTest0001ImgWrite = "./test/png/img-png-test0001-out-2.png"

    var fsO = File(pngTest0001ImgWrite, OpenOption.CreateOrTruncate(true))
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
}
