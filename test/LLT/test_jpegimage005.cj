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
    let grayImage = image.Alpha()
    let grayImage2 = image.Alpha(Array<UInt8>(100, {_=>0}), 100, Rectangle(100, 100, 100, 100))
    let grayImage3 = image.Alpha(Rectangle(Point(100, 100), Point(500, 500)))
    grayImage3.subImage(Rectangle(Point(180, 180), Point(290, 290)))
    grayImage3.eq(Alpha())

    if (grayImage2.colorModel().toString() != "Alpha" || grayImage2.bounds().toString() != "(100, 100) - (100, 100)" ||
        // grayImage2.at(10, 10).hashCode().toString() != "7735153549196370766" ||
        // grayImage2.rgba64At(10, 10).hashCode().toString() != "7900476628780356362" ||
        // grayImage2.alphaAt(10, 10).hashCode().toString() != "7735153549196370766" ||
        grayImage2.pixOffset(10, 10).toString() != "-9090" || 
        grayImage2.set(10, 10, RGBA64C()) != () ||
        grayImage2.setRGBA64(10, 10, RGBA64C()) != () || grayImage2.setAlpha(10, 10, AlphaC()) != () ||
        grayImage2.opaque() != true || 
        // grayImage2.hashCode().toString() != "-3627638354018471756" ||
        // grayImage3.alphaAt(90, 90).hashCode().toString() != "7735153549196370766" ||
        grayImage3.set(190, 190, RGBA64C()) != () || grayImage3.setRGBA64(145, 145, RGBA64C()) != () ||
        grayImage3.setAlpha(190, 190, AlphaC()) != () || grayImage3.opaque() != false) {
        return -1
    }
    return 0
}
