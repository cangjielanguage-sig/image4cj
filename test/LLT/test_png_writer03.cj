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
    let c1 = CompressionLevel.DefaultCompression 
    let c2 = CompressionLevel.NoCompression  
    let c3 = CompressionLevel.BestSpeed  
    let c4 = CompressionLevel.BestCompression 

    if(
        c1.hashCode() != 0 ||
        c2.hashCode() != -1 ||
        c3.hashCode() != -2 ||
        c4.hashCode() != -3
    ) {
        return -1
    }
    return 0
}
