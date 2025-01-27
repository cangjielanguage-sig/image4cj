# JPEG 模块

## 读取图片

```cangjie
import std.io.*
from image import image4cj.color.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*
from image import jpeg.*

main() {
    jpeg.register() // 添加JPEG模块
    let fsI = File("./test/jpeg/img-jpeg-test0001.jpg", Read, Open) // 创建文件流
    if (fsI.canRead()) {
        let jpegImg = jpeg.decode(fsI) // 解码图片
        fsI.close()
        let (r, g, b, a) = jpegImg.at(0, 0).rgba() // 获取 x=0, y=0 像素的颜色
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
from image import jpeg.*

main() {
    jpeg.register() // 添加JPEG模块
    let fsI = File("./test/testdata/img-jpeg-test0001.jpg", Read, Open) // 创建文件流
    if (fsI.canRead()) {
        let jpegImg = jpeg.decode(fsI) // 解码图片
        fsI.close()
        let fsO = File("./test/jpeg/img-jpeg-test0001-out.jpg", ReadWrite, ForceCreate) // 打开或创建输出文件
        if (fsO.canWrite()) {
            jpeg.encode(fsO, jpegImg, jpeg.Options(50)) // 编码图片并保存至对应文件流，图片质量为50%
        }
        fsO.close()
    }
}
```

## 模块贡献
[@changeden](https://gitee.com/changeden)
