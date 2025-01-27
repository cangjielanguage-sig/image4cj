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
    let n = NRGBAC(10,10,10,10)
    let n1 = NRGBA64C(10,10,10,10)
    let n2 = AlphaC(64)
    n2.rgba()
    let n3 = Alpha16C(64)
    n3.rgba()
    let n4 = Gray16C(64)
    n4.rgba()
    let p = Palette()
    
    if(
        rgbaModel(NRGBAC()).hashCode().toString() != "7959067691055958456" ||
        rgbaModel(RGBAC()).hashCode().toString() != "7959067691055958456" ||
        rgba64Model(RGBA64C()).hashCode().toString() != "7900476628780356362" ||
        rgba64Model(GrayC()).hashCode().toString() != "7900476628780290827" ||
        nrgbaModel(GrayC()).hashCode().toString() != "5795757503608666220" ||
        nrgbaModel(NRGBAC()).hashCode().toString() != "5795757503608666987" ||
        nrgba64Model(NRGBA64C()).hashCode().toString() != "4952661983244317910" ||
        nrgba64Model(GrayC()).hashCode().toString() != "4952661983244252375" ||
        alphaModel(AlphaC()).hashCode().toString() != "7735153549196370766" ||
        alphaModel(GrayC()).hashCode().toString() != "7735153549196370545" ||
        alpha16Model(Alpha16C()).hashCode().toString() != "7735153523587560939" ||
        alpha16Model(GrayC()).hashCode().toString() != "7735153523586971112" ||
        grayModel(GrayC()).hashCode().toString() != "7735154202738515744" ||
        gray16Model(Gray16C()).hashCode().toString() != "7735153559219787531" ||
        gray16Model(GrayC()).hashCode().toString() != "7735153559219787531" ||
        p.convert(GrayC()).hashCode().toString() != "-8244754795006853302" ||
        p.index(GrayC()) != 0 
    ) {
        return -1
    }
    return 0
}
