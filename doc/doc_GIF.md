# GIF 模块

## 读取图片

```cangjie
import std.io.*
from image import image4cj.color.*
from image import image4cj.color.palette.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*
from image import image4cj.gif.*
from image import image4cj.gif.*
from image import image4cj.gif.lzw.*

main() {
    gif.register() // 添加GIF模块
    var fsI = File("./test/gif/img-gif-test0001.gif", Read, Open) // 创建文件流
    if (fsI.canRead()) {
        let gifImg = gif.decode(fsI) // 解码第一帧图片
        fsI.close()
        let (r, g, b, a) = gifImg.at(0, 0).rgba() // 获取 x=0, y=0 像素的颜色
        println("r=${r} g=${g} b=${b} a=${a}")
    }

    fsI = File("./test/gif/img-gif-test0001.gif", Read, Open) // 创建文件流
    if (fsI.canRead()) {
        let gifImg = gif.decodeAll(fsI) // 解码所有帧图片
        fsI.close()
    }
}
```

## 写入图片

```cangjie
import std.io.*
from image import image4cj.color.*
from image import image4cj.color.palette.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*
from image import image4cj.gif.*
from image import image4cj.gif.*
from image import image4cj.gif.lzw.*

main() {
    gif.register() // 添加GIF模块
    var fsI = File("./test/testdata/img-gif-test0001.gif", Read, Open) // 创建文件流
    if (fsI.canRead()) {
        let gifImg = gif.decode(fsI) // 解码第一帧图片
        fsI.close()
        let fsO = File("./test/gif/img-gif-test0001-out.gif", ReadWrite, ForceCreate) // 打开或创建输出文件
        if (fsO.canWrite()) {
            gif.encode(fsO, gifImg, None) // 编码第一帧图片并保存至对应文件流
        }
        fsO.close()
    }

    fsI = File("./test/testdata/img-gif-test0001.gif", Read, Open) // 创建文件流
    if (fsI.canRead()) {
        let gifImg = gif.decodeAll(fsI) // 解码所有帧图片
        fsI.close()
        let fsO = File("./test/gif/img-gif-test0001-out.all.gif", ReadWrite, ForceCreate) // 打开或创建输出文件
        if (fsO.canWrite()) {
            gif.encodeAll(fsO, gifImg) // 编码所有帧图片并保存至对应文件流
        }
        fsO.close()
    }
}
```

## 模块贡献
[@changeden](https://gitee.com/changeden)
