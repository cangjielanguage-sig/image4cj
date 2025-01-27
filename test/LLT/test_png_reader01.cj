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
    var s1 = ByteBuffer()
    s1.write(Array<UInt8>([1,2,3,4]))
    let d1 = Decoder(BufferedInputStream(s1))
    let res1 = d1.read(Array<UInt8>())

    var s2 = ByteBuffer()
    let d2 = Decoder(BufferedInputStream(s2))
    try {
        let res2 = d2.read(Array<UInt8>(1024, {_=>0}))
    }catch(e: Exception) {
        return 0
    }
    
    
    return -1
}
