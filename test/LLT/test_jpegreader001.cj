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

    var fsI = File("${path}/img-jpeg-test0001.jpg", Open(true, true))

    if (fsI.canRead()) {
        let imageConfig = jpeg.decodeConfig(fsI)
        fsI.close()

    }
    if(Component().toString() != "h=0 v=0 c=0 tq=0") {
        return -1
    }
    return 0
}
