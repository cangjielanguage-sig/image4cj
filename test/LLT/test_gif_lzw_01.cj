// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

import std.io.*
from image import image4cj.color.*
from image import image4cj.color.palette.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*
from image import image4cj.gif.*
from image import image4cj.gif.lzw.*
import std.os.posix.*

main() {
    var order1 = Order.LSB 
    var order2 = Order.MSB 
    if(!(order1 != order2)) {
       return -1 
    }
    return 0
}
