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

    if(png.decodeConfig(File(pngSrc, Open(true, true))).toString() != "color-model: NRGBA width: 273, height: 136") {
        return -1
    }
    return 0
}
