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
    let grayImage = image.NRGBA64()
    let grayImage2 = image.NRGBA64(Array<UInt8>(100, {_=>0}), 100, Rectangle(100, 100, 100, 100))
    let grayImage3 = image.NRGBA64(Rectangle(Point(100, 100), Point(500, 500)))
    grayImage3.subImage(Rectangle(Point(180, 180), Point(290, 290)))
    grayImage3.eq(Gray16())

    if (grayImage2.colorModel().toString() != "NRGBA" || grayImage2.bounds().toString() != "(100, 100) - (100, 100)" ||
        // grayImage2.at(10, 10).hashCode().toString() != "4952661983244317910" ||
        // grayImage2.nrgba64At(10, 10).hashCode().toString() != "4952661983244317910" ||
        // grayImage2.rgba64At(10, 10).hashCode().toString() != "7900476628780356362" ||
        grayImage2.pixOffset(10, 10).toString() != "-9720" || grayImage2.set(10, 10, RGBA64C()) != () ||
        grayImage2.setRGBA64(10, 10, RGBA64C()) != () || grayImage2.opaque() != true ||
        // grayImage2.hashCode().toString() != "-3627013334915447705" ||
        // grayImage3.rgba64At(190, 190).hashCode().toString() != "7900476628780356362" ||
        grayImage3.set(190, 190, RGBA64C()) != () || grayImage3.setRGBA64(145, 145, RGBA64C()) != () ||
        grayImage3.opaque() != false) {
        return -1
    }
    return 0
}
