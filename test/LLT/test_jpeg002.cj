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
        let jpegImg = jpeg.decode(fsI) // 解码图片
        fsI.close()
        let (r, g, b, a) = jpegImg.at(0, 0).rgba() // 获取 x=0, y=0 像素的颜色

        let nilColor = jpegImg.colorModel().convert(NilColor())
        let (rn,gn,bn,an) = nilColor.rgba()

        let gebac = jpegImg.colorModel().convert(RGBAC())
        let (rr,gr,br,ar) = gebac.rgba()

        if(
            r != 64764 || 
            g != 64764 || 
            b != 64764 || 
            a != 65535 || 
            rn != 0 || 
            gn != 34678 || 
            bn != 0 || 
            an != 65535 || 
            rr != 0 || 
            gr != 34678 || 
            br != 0 || 
            ar != 65535 
        ) {
            return -1
        }
        return 0
    }
    return 0
}