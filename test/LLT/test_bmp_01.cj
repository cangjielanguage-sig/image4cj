// DEPENDENCE: img-bmp-test0001.bmp
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
import std.io.*
from image import image4cj.color.*
from image import image4cj.color.palette.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*
from image import bmp.*
from image import png.*
import std.os.posix.*
import std.fs.*

main() {
    // var path: String = getcwd()
    // let test0001ImgSrc = "${path}/img-bmp-test0001.bmp"
    // let test0001ImgCopy = "${path}/img-bmp-test0001-out-0.bmp"

    // bmp.register()

    // var fsI = File(test0001ImgSrc, Open(true, true))
    // if (fsI.canRead()) {
    //     let img = bmp.decode(fsI) // 以指定格式读取图片
    //     // println((img as NRGBA).getOrThrow().pix)
    //     fsI.close()
    //     let fsO = File(test0001ImgCopy, Create(true))
    //     if (fsO.canWrite()) {
    //         bmp.encode(fsO, img) // 复制图片
    //     }
    //     fsO.close()
    // }
}
