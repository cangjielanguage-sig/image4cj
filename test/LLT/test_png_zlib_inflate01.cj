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

main() {
    let corrErr = CorruptInputError(404)
    let interErr = InternalError("error")
    let readerErr = ReadError(404)
    let writeErr = WriteError(404)

    let decompre = Decompressor()
    

    return 0
}
