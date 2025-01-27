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

main() {
    var fe = FormatError("error")
    var fe2 = FormatError("error2")

    if(fe.toString() != "png: invalid format: error") {
        return -1
    }
    if((fe == fe2)) {
        return -1
    }
    if(!(fe != fe2)) {
        return -1
    }
    return 0
}
