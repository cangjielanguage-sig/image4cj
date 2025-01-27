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
    let grayImage = image.Gray16()
    let grayImage2 = image.Gray16(Array<UInt8>(100, {_=>0}), 100, Rectangle(100, 100, 100, 100))
    let grayImage3 = image.Gray16(Rectangle(Point(100, 100), Point(500, 500)))
    grayImage3.subImage(Rectangle(Point(180, 180), Point(290, 290)))
    grayImage3.eq(Gray16())

    if (grayImage2.colorModel().toString() != "Gray16" || grayImage2.bounds().toString() != "(100, 100) - (100, 100)" ||
        // grayImage2.at(10, 10).hashCode().toString() != "7735153559219787531" ||
        // grayImage2.rgba64At(10, 10).hashCode().toString() != "7900476628780290827" ||
        // grayImage2.gray16At(10, 10).hashCode().toString() != "7735153559219787531" ||
        grayImage2.pixOffset(10, 10).toString() != "-9180" || grayImage2.set(10, 10, RGBA64C()) != () ||
        grayImage2.setRGBA64(10, 10, RGBA64C()) != () || grayImage2.setGray16(10, 10, Gray16C()) != () ||
        // grayImage2.opaque() != true || grayImage2.hashCode().toString() != "-3627138192310129886" ||
        // grayImage3.gray16At(190, 190).hashCode().toString() != "7735153559219787531" ||
        grayImage3.set(190, 190, RGBA64C()) != () || grayImage3.setRGBA64(145, 145, RGBA64C()) != () ||
        grayImage3.setGray16(190, 190, Gray16C()) != ()) {
        return -1
    }

    return 0
}
