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
    jpeg.register()
    let fsI = File("${path}/img-jpeg-test0001.jpg", Open(true, true))
    if (fsI.canRead()) {
        let fsO = File("${path}/img-jpeg-test0001-out.jpg", Create(true))
        let fs2 = File("${path}/img-jpeg-test0001-out2.jpg", Create(true))
        let fs3 = File("${path}/img-jpeg-test0001-out3.jpg", Create(true))
        let fs4 = File("${path}/img-jpeg-test0001-out4.jpg", Create(true))
        let jpegImg = jpeg.decode(fsI)
        fsI.close()
        if (fsO.canWrite()) {
            jpeg.encode(fsO, jpegImg, jpeg.Options(50))
        }
        if (fs2.canWrite()) {
            jpeg.encode(fs2, jpegImg, jpeg.Options(120))
        }
        if (fs3.canWrite()) {
            jpeg.encode(fs3, jpegImg, jpeg.Options(30))
        }
        if (fs4.canWrite()) {
            jpeg.encode(fs4, jpegImg, jpeg.Options())
        }
        fsO.close()
        fs2.close()
        fs3.close()
        fs4.close()
    }
}
