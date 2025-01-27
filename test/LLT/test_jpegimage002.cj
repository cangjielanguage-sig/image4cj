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
    let grayImage = image.RGBA()
    let grayImage2 = image.RGBA(Array<UInt8>(100, {_=>0}), 100, Rectangle(100, 100, 100, 100))
    let grayImage3 = image.RGBA(Rectangle(Point(100, 100), Point(500, 500)))
    grayImage3.subImage(Rectangle(Point(150, 150), Point(200, 200)))
    grayImage3.eq(RGBA())

    if (grayImage2.colorModel().toString() != "RGBA" || grayImage2.bounds().toString() != "(100, 100) - (100, 100)" ||
        // grayImage2.at(10, 10).hashCode().toString() != "7959067691055958456" ||
        // grayImage2.rgba64At(10, 10).hashCode().toString() != "7900476628780356362" ||
        // grayImage2.rgbaAt(10, 10).hashCode().toString() != "7959067691055958456" ||
        grayImage2.pixOffset(10, 10).toString() != "-9360" || 
        grayImage2.opaque() != true ||
        // grayImage2.hashCode().toString() != "-993030859235753542" || grayImage3.rgbaAt(200, 200).hashCode().toString() !=
        // "7959067691055958456" || grayImage3.rgba64At(200, 200).hashCode().toString() != "7900476628780356362" ||
        grayImage3.opaque() != false) {
        return -1
    }
    return 0
}
