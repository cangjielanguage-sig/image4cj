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
    //try {
    //    FileInfo("./test/testdata/img-jpeg-test0001-out.jpg").delete()
    //} catch (e: Exception) {}
    //try {
    //     FileInfo("./test/testdata/img-jpeg-test0001-out-1.jpg").delete()
    //} catch (e: Exception) {}
    var path: String = getcwd()
    jpeg.register()

    var fsI = File("${path}/img-jpeg-test0001.jpg", Open(true, true))

    if (fsI.canRead()) {
        let jpegImg = jpeg.decode(fsI)
        fsI.close()
        let fsO = File("${path}/img-jpeg-test0001-out.jpg", Create(true))
        if (fsO.canWrite()) {
            jpeg.encode(fsO, jpegImg, jpeg.Options(50))
        }
        fsO.close()
    }

    fsI = File("${path}/img-jpeg-test0001-out.jpg", Open(true, true))
    if (fsI.canRead()) {
        let (jpegImg, fmt) = image.decodeFormat(fsI)
        fsI.close()
        let fsO = File("${path}/img-jpeg-test0001-out-1.jpg", Create(true))
        if (fsO.canWrite()) {
            jpeg.encode(fsO, jpegImg, jpeg.Options(85))
        }
        fsO.close()
        if(fmt != "jpeg") {
            return -1
        }
    }
    return 0
}
