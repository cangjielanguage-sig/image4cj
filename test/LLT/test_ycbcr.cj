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
    if(YCbCrSubsampleRatio444 == YCbCrSubsampleRatio411) {
        return 1
    }
    if(
        YCbCrSubsampleRatio444.toString() != "YCbCrSubsampleRatio444" ||
        YCbCrSubsampleRatio422.toString() != "YCbCrSubsampleRatio422" ||
        YCbCrSubsampleRatio420.toString() != "YCbCrSubsampleRatio420" ||
        YCbCrSubsampleRatio440.toString() != "YCbCrSubsampleRatio440" ||
        YCbCrSubsampleRatio411.toString() != "YCbCrSubsampleRatio411" ||
        YCbCrSubsampleRatio410.toString() != "YCbCrSubsampleRatio410" ||
        YCbCrSubsampleRatio444.hashCode().toString() != "7735153533877101663" ||
        YCbCrSubsampleRatio422.hashCode().toString() != "7735153533877102483" ||
        YCbCrSubsampleRatio420.hashCode().toString() != "7735153533877102485" ||
        YCbCrSubsampleRatio440.hashCode().toString() != "7735153533877101651" ||
        YCbCrSubsampleRatio411.hashCode().toString() != "7735153533877102581" ||
        YCbCrSubsampleRatio410.hashCode().toString() != "7735153533877102580"
    ) {
        return -1
    }
    return 0
}
