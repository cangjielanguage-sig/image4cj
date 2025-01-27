import std.io.*
import std.fs.*
from image import image4cj.color.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*
from image import jpeg.*

main() {
    let jpegTest0001ImgSrc = "./test/jpeg/img-jpeg-test0001.jpg"
    let jpegTest0001ImgCopy = "./test/jpeg/img-jpeg-test0001-out-0.jpg"
    let jpegTest0001ImgFmt = "./test/jpeg/img-jpeg-test0001-out-1.jpg"

    jpeg.register()

    // 读取原始文件
    var fsI = File(jpegTest0001ImgSrc, OpenOption.Open(true, true))
    if (fsI.canRead()) {
        let jpegImg = jpeg.decode(fsI) // 以指定格式读取图片
        fsI.close()
        let fsO = File(jpegTest0001ImgCopy, OpenOption.CreateOrTruncate(true))
        if (fsO.canWrite()) {
            jpeg.encode(fsO, jpegImg, jpeg.Options(50)) // 复制图片
        }
        fsO.close()
    }

    // 读取复制后的图片
    fsI = File(jpegTest0001ImgCopy, OpenOption.Open(true, true))
    if (fsI.canRead()) {
        let (jpegImg, fmt) = image.decodeFormat(fsI) // 以格式解码方式读取图片
        fsI.close()
        println(fmt)
        let fsO = File(jpegTest0001ImgFmt, OpenOption.CreateOrTruncate(true))
        if (fsO.canWrite()) {
            jpeg.encode(fsO, jpegImg, jpeg.Options(85)) // 复制副本
        }
        fsO.close()
    }

    // 读取复制后的副本
    fsI = File(jpegTest0001ImgFmt, OpenOption.Open(true, true))
    if (fsI.canRead()) {
        let (config, fmt) = image.decodeFormatConfig(fsI) // 以格式配置形式获取图片信息
        fsI.close()
        println(config)
        println(fmt)
    }
}
