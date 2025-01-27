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
import std.collection.*
import std.os.posix.*
import std.fs.*

main() {
    var path: String = getcwd()
    let pngSrc = "${path}/img-png-test0001.png"

    var fsI = File(pngSrc, Open(true, true))
    if (fsI.canRead()) {
        let f = Decompressor(fsI, Array<UInt8>([2, 4, 5]))
        let fsO = File("${path}/img-png-test0001-reset-2.png", Create(true))
        if (fsO.canWrite()) {
            f.reset(fsO, Array<UInt8>([2, 4, 5]))
        }
        f.close()
    }

    return 0
}
