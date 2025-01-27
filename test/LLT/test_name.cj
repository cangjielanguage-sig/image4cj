// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

import std.io.*
from image import image4cj.color.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*
from image import jpeg.*

main() {
    let form = Uniform(color.GrayC(127))
    let (r, g, b, a) = form.rgba()

    if(
        r != 32639 ||
        g != 32639 ||
        b != 32639 ||
        a != 65535 ||
        form.colorModel().toString() != "Uniform" ||
        form.convert(color.NRGBA64C()).hashCode().toString() != "4952661983244317910" ||
        form.bounds().toString() != "(-1000000000, -1000000000) - (1000000000, 1000000000)" ||
        form.at(10,10).hashCode().toString() != "7735154202738515617" ||
        form.rgba64At(10,10).hashCode().toString() != "7900476654211906092" ||
        form.opaque() != true ||
        form.hashCode().toString() != "5774057972730637612" ||
        form.eq(Gray16()) != false ||
        form.toString() != "Uniform"
    ) {
        return -1
    }
    return 0
}
