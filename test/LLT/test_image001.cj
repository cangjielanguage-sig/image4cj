// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
import std.io.*
import std.fs.*
from image import image4cj.color.*
from image import image4cj.color.palette.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*

main() {
    try {
        let f = File("./f0", CreateOrTruncate(true))
        f.write([0, 0, 0])
        f.seek(Begin(0))
        let (_, _) = decodeFormat(f)
    } catch (e: Exception) {
        // e.printStackTrace()
    }
    try {
        let f = File("./f0", CreateOrTruncate(true))
        f.write([0, 0, 0])
        f.seek(Begin(0))
        let (_, _) = decodeFormatConfig(f)
    } catch (e: Exception) {
        // e.printStackTrace()
    }
    0
}
