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
    let grayImage = image.Gray()
    let grayImage2 = image.Gray(Array<UInt8>(100, {_=>0}), 100, Rectangle(100, 100, 100, 100))
    let grayImage3 = image.Gray(Rectangle(Point(100, 100), Point(500, 500)))
    grayImage3.subImage(Rectangle(Point(150, 150), Point(200, 200)))
    grayImage3.eq(Gray())

    if (grayImage2.colorModel().toString() != "Gray" || grayImage2.bounds().toString() != "(100, 100) - (100, 100)" ||
        // grayImage2.at(10, 10).hashCode().toString() != "7735154202738515744" ||
        // grayImage2.rgba64At(10, 10).hashCode().toString() != "7900476628780290827" ||
        // grayImage2.grayAt(10, 10).hashCode().toString() != "7735154202738515744" ||
        grayImage2.pixOffset(10, 10).toString() != "-9090" || 
        grayImage2.opaque() != true
        // grayImage2.hashCode().toString() != "-992984600145973361" || grayImage3.grayAt(200, 200).hashCode().toString() !=
        // "7735154202738515744" || nilImage.hashCode().toString() != "-8244754794999305938"
        ) {
        return -1
    }

    return 0
}
