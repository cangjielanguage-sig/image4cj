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
    let grayImage = image.Alpha16()
    let grayImage2 = image.Alpha16(Array<UInt8>(100, {_=>0}), 100, Rectangle(100, 100, 100, 100))
    let grayImage3 = image.Alpha16(Rectangle(Point(100, 100), Point(500, 500)))
    grayImage3.subImage(Rectangle(Point(180, 180), Point(290, 290)))
    grayImage3.eq(Alpha16())

    if (grayImage2.colorModel().toString() != "Alpha16" || grayImage2.bounds().toString() != "(100, 100) - (100, 100)" ||
        // grayImage2.at(10, 10).hashCode().toString() != "7735153523587560939" ||
        // grayImage2.rgba64At(10, 10).hashCode().toString() != "7900476628780356362" ||
        // grayImage2.alpha16At(10, 10).hashCode().toString() != "7735153523587560939" ||
        grayImage2.pixOffset(10, 10).toString() != "-9180" || grayImage2.set(10, 10, RGBA64C()) != () ||
        grayImage2.setRGBA64(10, 10, RGBA64C()) != () || grayImage2.setAlpha16(10, 10, Alpha16C()) != () ||
        // grayImage2.opaque() != true || grayImage2.hashCode().toString() != "-3627252068168861836" ||
        // grayImage3.alpha16At(190, 190).hashCode().toString() != "7735153523587560939" ||
        grayImage3.set(190, 190, RGBA64C()) != () || grayImage3.setRGBA64(145, 145, RGBA64C()) != () ||
        grayImage3.setAlpha16(190, 190, Alpha16C()) != () || grayImage3.opaque() != false) {
        return -1
    }
    return 0
}
