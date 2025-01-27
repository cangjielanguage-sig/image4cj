# PNG 模块

## 读取图片

```cangjie
import std.io.*
from image import image4cj.color.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*
from image import png.*
from image import png.zlib.*

main() {
    png.register() // 添加PNG模块
    let fsI = File("./test/png/img-png-test0001.png", Read, Open) // 创建文件流
    if (fsI.canRead()) {
        let pngImg = png.decode(fsI) // 解码图片
        fsI.close()
        let (r, g, b, a) = pngImg.at(0, 0).rgba() // 获取 x=0, y=0 像素的颜色
        println("r=${r} g=${g} b=${b} a=${a}")
    }
}
```

## 写入图片

```cangjie
import std.io.*
from image import image4cj.color.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*
from image import png.*
from image import png.zlib.*

main() {
    png.register() // 添加PNG模块
    let fsI = File("./test/testdata/img-png-test0001.png", Read, Open) // 创建文件流
    if (fsI.canRead()) {
        let pngImg = png.decode(fsI) // 解码图片
        fsI.close()
        let fsO = File("./test/png/img-png-test0001-out.png", ReadWrite, ForceCreate) // 打开或创建输出文件
        if (fsO.canWrite()) {
            png.encode(fsO, pngImg) // 编码图片并保存至对应文件流
        }
        fsO.close()
    }
}
```

## 模块贡献
[@changeden](https://gitee.com/changeden)
