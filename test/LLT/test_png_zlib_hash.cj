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
    var d = Digest()

    let m = d.marshalBinary()

    d.unmarshalBinary(Array<UInt8>([97, 100, 108, 1, 0, 0, 0, 1]))

    let res = d.sum(Array<UInt8>([97, 100, 108, 1, 0, 0, 0, 1]))

    let adcheck = adler32Checksum(Array<UInt8>([97, 100, 108, 1, 0, 0, 0, 1]))

    if(
        d.blockSize() != 4 ||
        m.toString() != "[97, 100, 108, 1, 0, 0, 0, 1]" ||
        res.toString() != "[97, 100, 108, 1, 0, 0, 0, 1, 0, 0, 0, 1]" ||
        adcheck != 140116276
    ) {
        return -1
    }
    return 0
}
