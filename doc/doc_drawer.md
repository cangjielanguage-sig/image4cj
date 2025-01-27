# 图片处理

## 普通裁剪

```cangjie
import std.io.*
from image import image4cj.color.*
from image import image4cj.color.palette.*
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
        let dstImg = crop(pngImg, 136, 36, cropX: 236, cropY: 100)
        let fsO = File("./test/png/img-png-test0001-out.png", ReadWrite, ForceCreate) // 打开或创建输出文件
        if (fsO.canWrite()) {
            png.encode(fsO, dstImg) // 编码图片并保存至对应文件流
        }
        fsO.close()
    }
}
```

## 圆形裁剪

```cangjie
import std.io.*
from image import image4cj.color.*
from image import image4cj.color.palette.*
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
        let dstImg = cropCircle(pngImg, cropRadius: 64, cropX: 136, cropY: 68)
        let fsO = File("./test/png/img-png-test0001-out.png", ReadWrite, ForceCreate) // 打开或创建输出文件
        if (fsO.canWrite()) {
            png.encode(fsO, dstImg) // 编码图片并保存至对应文件流
        }
        fsO.close()
    }
}
```

## 圆角矩形裁剪

```cangjie
import std.io.*
from image import image4cj.color.*
from image import image4cj.color.palette.*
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
        let dstImg = cropRoundedCorner(pngImg, 16)
        let fsO = File("./test/png/img-png-test0001-out.png", ReadWrite, ForceCreate) // 打开或创建输出文件
        if (fsO.canWrite()) {
            png.encode(fsO, dstImg) // 编码图片并保存至对应文件流
        }
        fsO.close()
    }
}
```

## 亮度调节

```cangjie
import std.io.*
from image import image4cj.color.*
from image import image4cj.color.palette.*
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
        let dstImg = bright(pngImg, 100)
        let fsO = File("./test/png/img-png-test0001-out.png", ReadWrite, ForceCreate) // 打开或创建输出文件
        if (fsO.canWrite()) {
            png.encode(fsO, dstImg) // 编码图片并保存至对应文件流
        }
        fsO.close()
    }
}
```

## 对比度调节

```cangjie
import std.io.*
from image import image4cj.color.*
from image import image4cj.color.palette.*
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
        let dstImg = contrast(pngImg, 75, thresholdValue: 128)
        let fsO = File("./test/png/img-png-test0001-out.png", ReadWrite, ForceCreate) // 打开或创建输出文件
        if (fsO.canWrite()) {
            png.encode(fsO, dstImg) // 编码图片并保存至对应文件流
        }
        fsO.close()
    }
}
```

## 缩放处理

```cangjie
import std.io.*
from image import image4cj.color.*
from image import image4cj.color.palette.*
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
        let dstImg = resize(pngImg, 136, 68, resizeMode: Pad(color.RGBAC(79, 79, 79, 255)))
        let fsO = File("./test/png/img-png-test0001-out.png", ReadWrite, ForceCreate) // 打开或创建输出文件
        if (fsO.canWrite()) {
            png.encode(fsO, dstImg) // 编码图片并保存至对应文件流
        }
        fsO.close()
    }
}
```

## 中心旋转

```cangjie
import std.io.*
from image import image4cj.color.*
from image import image4cj.color.palette.*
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
        let dstImg = rotate(pngImg, 90)
        let fsO = File("./test/png/img-png-test0001-out.png", ReadWrite, ForceCreate) // 打开或创建输出文件
        if (fsO.canWrite()) {
            png.encode(fsO, dstImg) // 编码图片并保存至对应文件流
        }
        fsO.close()
    }
}
```

## 锐化处理

```cangjie
import std.io.*
from image import image4cj.color.*
from image import image4cj.color.palette.*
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
        let customSharpenFilter: SharpenFilter = [[1, 2, 1], [2, 4, 2], [1, 2, 1]]
        let dstImg = sharpen(pngImg, 80, sharpenThreshold: 16, filter: customSharpenFilter)
        let fsO = File("./test/png/img-png-test0001-out.png", ReadWrite, ForceCreate) // 打开或创建输出文件
        if (fsO.canWrite()) {
            png.encode(fsO, dstImg) // 编码图片并保存至对应文件流
        }
        fsO.close()
    }
}
```
