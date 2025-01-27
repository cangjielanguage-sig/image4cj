// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
import std.io.*
from image import image4cj.color.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*
from image import jpeg.*
import std.collection.*

main() {
    jpeg.register()
    let grayImage = image.RGBA64()
    let grayImage2 = image.RGBA64(Array<UInt8>(100, {_=>0}), 100, Rectangle(100, 100, 100, 100))
    let grayImage3 = image.RGBA64(Rectangle(Point(100, 100), Point(500, 500)))
    grayImage3.subImage(Rectangle(Point(150, 150), Point(200, 200)))
    grayImage3.eq(RGBA64())

    if (grayImage2.colorModel().toString() != "RGBA64" || grayImage2.bounds().toString() != "(100, 100) - (100, 100)" ||
        // grayImage2.at(10, 10).hashCode().toString() != "7900476628780356362" ||
        // grayImage2.rgba64At(10, 10).hashCode().toString() != "7900476628780356362" ||
        grayImage2.pixOffset(10, 10).toString() != "-9720" || 
        grayImage2.opaque() != true 
        // grayImage2.hashCode().toString() != "-991122128759957641"
        ) {
        return -1
    }
    return 0
}
