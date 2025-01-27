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
    let grayImage = image.NRGBA()
    let grayImage2 = image.NRGBA(Array<UInt8>(100, {_=>0}), 100, Rectangle(100, 100, 100, 100))
    let grayImage3 = image.NRGBA(Rectangle(Point(100, 100), Point(500, 500)))
    grayImage3.subImage(Rectangle(Point(180, 180), Point(290, 290)))
    grayImage3.eq(NRGBA())

    if (grayImage2.colorModel().toString() != "NRGBA" || grayImage2.bounds().toString() != "(100, 100) - (100, 100)" ||
        // grayImage2.at(10, 10).hashCode().toString() != "5795757503608666987" ||
        // grayImage2.rgba64At(10, 10).hashCode().toString() != "7900476628780356362" ||
        // grayImage2.nrgbaAt(10, 10).hashCode().toString() != "5795757503608666987" ||
        grayImage2.pixOffset(10, 10).toString() != "-9360" || 
        grayImage2.set(10, 10, RGBA64C()) != () ||
        grayImage2.setRGBA64(10, 10, RGBA64C()) != () || grayImage2.setNRGBA(10, 10, NRGBAC()) != () ||
        grayImage2.opaque() != true || 
        // grayImage2.hashCode().toString() != "-3627644408109493101" ||
        // grayImage3.nrgbaAt(200, 200).hashCode().toString() != "5795757503608666987" ||
        grayImage3.set(200, 200, RGBA64C()) != () || grayImage3.setRGBA64(200, 200, RGBA64C()) != () ||
        grayImage3.setNRGBA(200, 200, NRGBAC()) != () || grayImage3.opaque() != false) {
        return -1
    }

    return 0
}
