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
    let formatError =  FormatError("error") 

    let unsupportedError = UnsupportedError("error")
    let unsupportedError2 = UnsupportedError("error2")

    if(unsupportedError == unsupportedError2) {
        return 0
    }

    if(unsupportedError != unsupportedError2) {
        return 0
    }

    if(formatError.toString() != "FormatError: invalid JPEG format: error") {
        return -1
    }

    if(unsupportedError.toString() != "UnsupportedError: unsupported JPEG feature: error") {
        return -1
    }

    return 1
}
