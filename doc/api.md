# image 库

## 介绍

提供基础图片处理能力。

### color 图片颜色包

#### class NilColor

```
public class NilColor <: Color {
    /*
     * NilColor 的 rgba 值
     *
     * 返回值 (UInt32, UInt32, UInt32, UInt32) - 对应的 rgba 值
     */
    public func rgba(): (UInt32, UInt32, UInt32, UInt32)

    /*
     * NilColor 的 hash 值
     *
     * 返回值 Int64 - 对应的 hash 值
     */
    public func hashCode(): Int64

    /*
     * NilColor 的 String 值
     *
     * 返回值 String - 对应的 String 值
     */
    public func toString(): String
}
```

#### class RGBAC

```
public class RGBAC <: Color & ToString {
    /*
     * RGBAC 无参构造
     */
    public init() {}

    /*
     * RGBAC 有参构造
     *
     * 参数 r - 红色
     * 参数 g - 绿色
     * 参数 b - 蓝色
     * 参数 a - 透明度
     */
    public init(r: UInt8, g: UInt8, b: UInt8, a: UInt8) {
        this.r = r
        this.g = g
        this.b = b
        this.a = a
    }

    /*
     * RGBAC 的 rgba 值
     *
     * 返回值 (UInt32, UInt32, UInt32, UInt32) - 对应的 rgba 值
     */
    public func rgba(): (UInt32, UInt32, UInt32, UInt32)

    /*
     * RGBAC 的 hash 值
     *
     * 返回值 Int64 - 对应的 hash 值
     */
    public func hashCode(): Int64 

    /*
     * RGBAC 的 String 值
     *
     * 返回值 String - 对应的 String 值
     */
    public func toString(): String 
}
```

#### class RGBA64C

```
public class RGBA64C <: Color {

    /*
     * 无参构造
     */
    public init() {}

    /*
     * 有参构造
     *
     * 参数 r - 红色
     * 参数 g - 绿色
     * 参数 b - 蓝色
     * 参数 a - 透明度
     */
    public init(r: UInt16, g: UInt16, b: UInt16, a: UInt16)

    /*
     * rgba 值
     *
     * 返回值 (UInt32,UInt32,UInt32,UInt32)
     */
    public func rgba(): (UInt32, UInt32, UInt32, UInt32)

    /*
     * hash 值
     *
     * 返回值 Int64
     */
    public func hashCode(): Int64

    /*
     * string 值
     *
     * 返回值 String
     */
    public func toString(): String
}
```

#### class NRGBAC

```
public class NRGBAC <: Color {

    /*
     * 无参构造
     */
    public init() {}

    /*
     * 有参构造
     *
     * 参数 r - 红色
     * 参数 g - 绿色
     * 参数 b - 蓝色
     * 参数 a - 透明度
     */
    public init(r: UInt8, g: UInt8, b: UInt8, a: UInt8)

    /*
     * rgba 值
     *
     * 返回值 (UInt32,UInt32,UInt32,UInt32)
     */
    public func rgba(): (UInt32, UInt32, UInt32, UInt32)

    /*
     * hash 值
     *
     * 返回值 Int64
     */
    public func hashCode(): Int64

    /*
     * string 值
     *
     * 返回值 String
     */
    public func toString(): String
}
```

#### class NRGBA64C

```
public class NRGBA64C <: Color {

    /*
     * 无参构造
     */
    public init() {}

    /*
     * 有参构造
     *
     * 参数 r - 红色
     * 参数 g - 绿色
     * 参数 b - 蓝色
     * 参数 a - 透明度
     */
    public init(r: UInt16, g: UInt16, b: UInt16, a: UInt16)

    /*
     * rgba 值
     *
     * 返回值 (UInt32,UInt32,UInt32,UInt32)
     */
    public func rgba(): (UInt32, UInt32, UInt32, UInt32)

    /*
     * hash 值
     *
     * 返回值 Int64
     */
    public func hashCode(): Int64

    /*
     * string 值
     *
     * 返回值 String
     */
    public func toString(): String
}
```

#### class AlphaC

```
public class AlphaC <: Color {

    /*
     * 无参构造
     */
    public init() {}

    /*
     * 有参构造
     *
     * 参数 a - 透明度
     */
    public init(a: UInt8)

    /*
     * rgba 值
     *
     * 返回值 (UInt32,UInt32,UInt32,UInt32)
     */
    public func rgba(): (UInt32, UInt32, UInt32, UInt32)

    /*
     * hash 值
     *
     * 返回值 Int64
     */
    public func hashCode(): Int64

    /*
     * string 值
     *
     * 返回值 String
     */
    public func toString(): String
}
```

#### class Alpha16C

```
public class Alpha16C <: Color {

    /*
     * 无参构造
     */
    public init() {}

    /*
     * 有参构造
     *
     * 参数 a - 透明度
     */
    public init(a: UInt16)

    /*
     * rgba 值
     *
     * 返回值 (UInt32,UInt32,UInt32,UInt32)
     */
    public func rgba(): (UInt32, UInt32, UInt32, UInt32)

    /*
     * hash 值
     *
     * 返回值 Int64
     */
    public func hashCode(): Int64

    /*
     * string 值
     *
     * 返回值 String
     */
    public func toString(): String
}
```

#### class GrayC

```
public class GrayC <: Color {

    /*
     * 无参构造
     */
    public init() {}

    /*
     * 有参构造
     *
     * 参数 y - 灰值
     */
    public init(y: UInt8)

    /*
     * rgba 值
     *
     * 返回值 (UInt32,UInt32,UInt32,UInt32)
     */
    public func rgba(): (UInt32, UInt32, UInt32, UInt32)

    /*
     * hash 值
     *
     * 返回值 Int64
     */
    public func hashCode(): Int64

    /*
     * string 值
     *
     * 返回值 String
     */
    public func toString(): String
}
```

#### class Gray16C

```
public class Gray16C <: Color {

    /*
     * 无参构造
     */
    public init() {}

    /*
     * 有参构造
     *
     * 参数 y - 灰值
     */
    public init(y: UInt16)

    /*
     * rgba 值
     *
     * 返回值 (UInt32,UInt32,UInt32,UInt32)
     */
    public func rgba(): (UInt32, UInt32, UInt32, UInt32)

    /*
     * hash 值
     *
     * 返回值 Int64
     */
    public func hashCode(): Int64

    /*
     * string 值
     *
     * 返回值 String
     */
    public func toString(): String
}
```

#### 颜色模式

```
public let RGBAModel: Model
public let RGBA64Model: Model
public let NRGBAModel: Model
public let NRGBA64Model: Model
public let AlphaModel: Model
public let Alpha16Model: Model
public let GrayModel: Model
public let Gray16Model: Model
```

### ycbcr

YCbCr 类型图片颜色定义

#### class YCbCr

```
public open class YCbCr <: Color {

    /*
     * 无参构造
     */
    public init() {}

    /*
     * 有参构造
     *
     * 参数 y - y值
     * 参数 cb - cb值
     * 参数 cr - cr值
     */
    public init(y: UInt8, cb: UInt8, cr: UInt8)

    /*
     * rgba 值
     *
     * 返回值 (UInt32,UInt32,UInt32,UInt32,)
     */
    public open func rgba(): (UInt32, UInt32, UInt32, UInt32)


    /*
     * 获取hash码
     *
     * 返回值 Int64
     */
    public open func hashCode(): Int64

    /*
     * string 值
     *
     * 返回值 String
     */
    public open func toString(): String
}
```

#### class NYCbCrA

```
public class NYCbCrA <: YCbCr {

    /*
     * 无参构造
     */
    public init() {}

    /*
     * 有参构造
     *
     * 参数 c - ycbcr实例
     * 参数 a - 透明度
     */
    public init(c: YCbCr, a: UInt8)

    /*
     * rgba 值
     *
     * 返回值 (UInt32,UInt32,UInt32,UInt32)
     */
    public override func rgba(): (UInt32, UInt32, UInt32, UInt32) 

    /*
     * hash 值
     *
     * 返回值 Int64
     */
    public override func hashCode(): Int64 

    /*
     * string 值
     *
     * 返回值 String
     */
    public func toString(): String
}

```
#### class CMYK

```
public class CMYK <: Color {

    /*
     * rgba 值
     *
     * 返回值 (UInt32,UInt32,UInt32,UInt32)
     */
    public func rgba(): (UInt32, UInt32, UInt32, UInt32)

    /*
     * hashCode 值
     *
     * 返回值 Int64
     */
    public func hashCode(): Int64

    /*
     * String 值
     *
     * 返回值 String
     */
    public func toString(): String 
}
```

### drawer

图片渲染包，渲染操作

#### enum Op

```
public enum Op <: Hashable {
    Over | Src

    public func hashCode(): Int64

    public operator func ==(op: Op): Bool

    public operator func !=(op: Op): Bool
}

/*
 * 图片渲染
 *
 * 参数 dst - 结果图片 
 * 参数 r - 画图范围矩形 
 * 参数 src - 原始图片 
 * 参数 sp - 原始图片起始坐标 
 * 参数 op - 操作方式 
 *
 * 返回值 ImageI
 * 返回值 Rectangle
 */
public func draw(dst: ImageI, r: Rectangle, src: Image, sp: Point, op: Op): (ImageI,Rectangle)

/*
 * 画板
 *
 * 参数 dst - 结果图片
 * 参数 r - 画图范围矩形 
 * 参数 src - 原始图片 
 * 参数 sp - 原始图片起始坐标 
 * 参数 mask - 覆盖图片 
 * 参数 mp - 覆盖图片起始坐标 
 * 参数 op - 操作方式 
 *
 * 返回值 (ImageI,Rectangle)
 */
public func drawMask(
    dst: ImageI,
    r: Rectangle,
    src: Image,
    sp: Point,
    mask: Image,
    mp: Point,
    op: Op
): (ImageI,Rectangle)
}

```

### image 

image 核心包

#### format

图片库工厂模式包装

```
/*
 * 解码格式
 *
 * 参数 r - File 文件
 *
 * 返回值 Image - 图片类型
 * 返回值 String - 文件名
 */
public func decodeFormat(r: File): (Image, String)

/*
 * 解码格式配置
 *
 * 参数 r - File 文件
 *
 * 返回值 Config - 图片格式
 * 返回值 String - 文件名
 */
public func decodeFormatConfig(r: File): (Config, String)

```

#### image

图片类型定义及操作核心

##### class Config

```
public class Config <: ToString {
    /*
     * 无参构造
     *
     */
    public init() {}

    /*
     * 有参构造
     *
     * 参数 colorModel - 颜色模型
     * 参数 width - 宽度
     * 参数 height - 高度
     */
    public init(colorModel: color.Model, width: Int64, height: Int64)

    /*
     * 图片格式转字符串
     *
     * 返回值 String
     */
    public func toString(): String

    /*
     * 判断两个图片格式是否相同
     *
     * 参数 r -
     *
     * 返回值 Bool
     */
    public operator func ==(r: Config): Bool
}
```

##### class RGBA

```
public open class RGBA <: RGBA64ImageI & ImageT {

    /*
     * 无参构造
     */
    public init() {}

    /*
     * 有参构造
     *
     * 参数 pix of collection.ArrayList<UInt8> - 像素信息
     * 参数 stride of Int64 - 每像素信息位数
     * 参数 rect of Rectangle - 图片尺寸边界
     */
    public init(pix: collection.ArrayList<UInt8>, stride: Int64, rect: Rectangle)

    /*
     * 此图片尺寸
     *
     * 参数 r - 图片尺寸边界
     *
     */
    public init(r: Rectangle)

    /*
     * 获取颜色模型
     *
     * 返回值 color.Model - 颜色模式
     */
    public func colorModel(): color.Model

    /*
     * 获取图片尺寸边界
     *
     * 返回值 Type of Rectangle
     */
    public func bounds(): Rectangle

    /*
     * 获取某坐标像素颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值 Type of color.Color
     */
    public func at(x: Int64, y: Int64): color.Color

    /*
     * 获取某坐标像素64位RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值color.RGBA64C
     */
    public func rgba64At(x: Int64, y: Int64): color.RGBA64C

    /*
     * 获取某坐标像素RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值 color.Color
     */
    public func rgbaAt(x: Int64, y: Int64): color.Color

    /*
     * 获取某坐标像素信息起始位
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值 Int64
     */
    public func pixOffset(x: Int64, y: Int64): Int64

    /*
     * 设置某坐标像素颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     *
     * @since 0.29.3
     */
    public func set(x: Int64, y: Int64, c: color.Color)

    /*
     * 设置某坐标像素64位RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     */
    public func setRGBA64(x: Int64, y: Int64, c: color.RGBA64C)

    /*
     * 设置某坐标像素RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     */
    public func setRGBA(x: Int64, y: Int64, c: color.RGBAC)

    /*
     * 获取某区域边界的图片
     *
     * 参数 r -
     *
     * 返回值 Image
     */
    public func subImage(r: Rectangle): Image

    /*
     * 是否不透明
     *
     * 返回值 Bool
     */
    public func opaque(): Bool

    /*
     * 获取hash码
     *
     * 返回值 Int64
     */
    public open func hashCode(): Int64

    /*
     * 判断两个图片颜色是否相同
     *
     * 参数 i -
     *
     * 返回值 Bool
     */
    public func eq(i: Image): Bool
}
```

##### class RGBA64

```
public class RGBA64 <: RGBA64ImageI & ImageT {

    /*
     * 无参构造
     */
    public init() {}

    /*
     * 有参构造
     *
     * 参数 pix of collection.ArrayList<UInt8> - 像素信息
     * 参数 stride of Int64 - 每像素信息位数
     * 参数 rect of Rectangle - 图片尺寸边界
     */
    public init(pix: collection.ArrayList<UInt8>, stride: Int64, rect: Rectangle)

    /*
     * 有参构造
     *
     * 参数 rect - 图片尺寸，宽高，起始坐标，结束坐标
     */
    public init(r: Rectangle)

    /*
     * 获取颜色模型
     *
     * 返回值 color.Model - 颜色模式
     */
    public func colorModel(): color.Model

    /*
     * 获取图片尺寸边界
     *
     * 返回值 Type of Rectangle
     */
    public func bounds(): Rectangle

    /*
     * 获取某坐标像素颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值 Type of color.Color
     */
    public func at(x: Int64, y: Int64): color.Color

    /*
     * 获取某坐标像素64位RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值color.RGBA64C
     */
    public func rgba64At(x: Int64, y: Int64): color.RGBA64C

    /*
     * 获取某坐标像素信息起始位
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值 Int64
     */
    public func pixOffset(x: Int64, y: Int64): Int64 

    /*
     * 设置某坐标像素颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     *
     * @since 0.29.3
     */
    public func set(x: Int64, y: Int64, c: color.Color)

    /*
     * 设置某坐标像素64位RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     */
    public func setRGBA64(x: Int64, y: Int64, c: color.RGBA64C)

    /*
     * 获取某区域边界的图片
     *
     * 参数 r -
     *
     * 返回值 Image
     */
    public func subImage(r: Rectangle): Image

    /*
     * 是否不透明
     *
     * 返回值 Bool
     */
    public func opaque(): Bool

    /*
     * hash 值
     *
     * 返回值 Int64
     */
    public func hashCode(): Int64

    /*
     * 是否相等
     *
     * 返回值 Bool
     */
    public func eq(i: Image): Bool
}
```

##### class NRGBA

```
public class NRGBA <: RGBA64ImageI & ImageT {

    public init() {}

    public init(pix: collection.ArrayList<UInt8>, stride: Int64, rect: Rectangle)

    public init(r: Rectangle)

    /*
     * 获取颜色模型
     *
     * 返回值 color.Model - 颜色模式
     */
    public func colorModel(): color.Model

    /*
     * 获取图片尺寸边界
     *
     * 返回值 Type of Rectangle
     */
    public func bounds(): Rectangle

    /*
     * 获取某坐标像素颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值 Type of color.Color
     */
    public func at(x: Int64, y: Int64): color.Color

    /*
     * 获取某坐标像素64位RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值color.RGBA64C
     */
    public func rgba64At(x: Int64, y: Int64): color.RGBA64C

    /*
     * 获取某坐标像素RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值color.NRGBAC
     */
    public func nrgbaAt(x: Int64, y: Int64): color.NRGBAC

    /*
     * 获取某坐标像素信息起始位
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值 Int64
     */
    public func pixOffset(x: Int64, y: Int64): Int64

    /*
     * 设置某坐标像素颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     *
     * @since 0.29.3
     */
    public func set(x: Int64, y: Int64, c: color.Color)

    /*
     * 设置某坐标像素64位RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     */
    public func setRGBA64(x: Int64, y: Int64, c: color.RGBA64C)

    /*
     * 设置某坐标像素NRGBA颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     */
    public func setNRGBA(x: Int64, y: Int64, c: color.NRGBAC)

    /*
     * 获取某区域边界的图片
     *
     * 参数 r -
     *
     * 返回值 Image
     */
    public func subImage(r: Rectangle): Image

    /*
     * 是否不透明
     *
     * 返回值 Bool
     */
    public func opaque(): Bool

    /*
     * hash 值
     *
     * 返回值 Int64
     */
    public func hashCode(): Int64

    /*
     * 是否相等
     *
     * 返回值 Bool
     */
    public func eq(i: Image): Bool
}
```

##### class NRGBA64

```
public class NRGBA64 <: RGBA64ImageI & ImageT {

    public init() {}

    public init(pix: collection.ArrayList<UInt8>, stride: Int64, rect: Rectangle)

    public init(r: Rectangle) 

    /*
     * 获取颜色模型
     *
     * 返回值 color.Model - 颜色模式
     */
    public func colorModel(): color.Model

    /*
     * 获取图片尺寸边界
     *
     * 返回值 Type of Rectangle
     */
    public func bounds(): Rectangle

    /*
     * 获取某坐标像素颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值 Type of color.Color
     */
    public func at(x: Int64, y: Int64): color.Color

    /*
     * 获取某坐标像素64位RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值color.RGBA64C
     */
    public func rgba64At(x: Int64, y: Int64): color.RGBA64C

    /*
     * 获取某坐标像素64位NRGBA颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值color.NRGBA64C
     */
    public func nrgba64At(x: Int64, y: Int64): color.NRGBA64C

    /*
     * 获取某坐标像素信息起始位
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值 Int64
     */
    public func pixOffset(x: Int64, y: Int64): Int64

    /*
     * 设置某坐标像素颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     *
     * @since 0.29.3
     */
    public func set(x: Int64, y: Int64, c: color.Color)

    /*
     * 设置某坐标像素64位RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     */
    public func setRGBA64(x: Int64, y: Int64, c: color.RGBA64C)

    /*
     * 设置某坐标像素64位NRGBA颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     */
    public func setNRGBA64(x: Int64, y: Int64, c: color.NRGBA64C)

    /*
     * 获取某区域边界的图片
     *
     * 参数 r -
     *
     * 返回值 Image
     */
    public func subImage(r: Rectangle): Image

    /*
     * 是否不透明
     *
     * 返回值 Bool
     */
    public func opaque(): Bool

    /*
     * hash 值
     *
     * 返回值 Int64
     */
    public func hashCode(): Int64

    /*
     * 是否相等
     *
     * 返回值 Bool
     */
    public func eq(i: Image): Bool
}

```

##### class Alpha

```
public class Alpha <: RGBA64ImageI & ImageT {
    public init() {}

    public init(pix: collection.ArrayList<UInt8>, stride: Int64, rect: Rectangle)

    public init(r: Rectangle)

    /*
     * 获取颜色模型
     *
     * 返回值 color.Model - 颜色模式
     */
    public func colorModel(): color.Model

    /*
     * 获取图片尺寸边界
     *
     * 返回值 Type of Rectangle
     */
    public func bounds(): Rectangle

    /*
     * 获取某坐标像素颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值 Type of color.Color
     */
    public func at(x: Int64, y: Int64): color.Color

    /*
     * 获取某坐标像素64位RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值color.RGBA64C
     */
    public func rgba64At(x: Int64, y: Int64): color.RGBA64C

    /*
     * 获取某坐标像素Alpha颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值color.AlphaC
     */
    public func alphaAt(x: Int64, y: Int64): color.AlphaC

    /*
     * 获取某坐标像素信息起始位
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值 Int64
     */
    public func pixOffset(x: Int64, y: Int64): Int64

    /*
     * 设置某坐标像素颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     *
     * @since 0.29.3
     */
    public func set(x: Int64, y: Int64, c: color.Color)

    /*
     * 设置某坐标像素64位RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     */
    public func setRGBA64(x: Int64, y: Int64, c: color.RGBA64C)

    /**
     * The Function is setAlpha
     *
     * @param x -
     * @param y -
     * @param c -
     *
     * @since 0.29.3
     */
    public func setAlpha(x: Int64, y: Int64, c: color.AlphaC)

    /*
     * 获取某区域边界的图片
     *
     * 参数 r -
     *
     * 返回值 Image
     */
    public func subImage(r: Rectangle): Image

    /*
     * 是否不透明
     *
     * 返回值 Bool
     */
    public func opaque(): Bool

    /*
     * hash 值
     *
     * 返回值 Int64
     */
    public func hashCode(): Int64

    /*
     * 是否相等
     *
     * 返回值 Bool
     */
    public func eq(i: Image): Bool
}
```
##### class Alpha16

```
public class Alpha16 <: RGBA64ImageI & ImageT {

    public init() {}

    public init(pix: collection.ArrayList<UInt8>, stride: Int64, rect: Rectangle)

    public init(r: Rectangle)

    /*
     * 获取颜色模型
     *
     * 返回值 color.Model - 颜色模式
     */
    public func colorModel(): color.Model

    /*
     * 获取图片尺寸边界
     *
     * 返回值 Type of Rectangle
     */
    public func bounds(): Rectangle

    /*
     * 获取某坐标像素颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值 Type of color.Color
     */
    public func at(x: Int64, y: Int64): color.Color

    /*
     * 获取某坐标像素64位RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值color.RGBA64C
     */
    public func rgba64At(x: Int64, y: Int64): color.RGBA64C

    /*
     * 获取某坐标像素16位Alpha颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值color.RGBA64C
     */
    public func alpha16At(x: Int64, y: Int64): color.Alpha16C

    /*
     * 获取某坐标像素信息起始位
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值 Int64
     */
    public func pixOffset(x: Int64, y: Int64): Int64

    /*
     * 设置某坐标像素颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     *
     * @since 0.29.3
     */
    public func set(x: Int64, y: Int64, c: color.Color)

    /*
     * 设置某坐标像素64位RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     */
    public func setRGBA64(x: Int64, y: Int64, c: color.RGBA64C)

    /*
     * 设置某坐标像素16位Alpha颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     */
    public func setAlpha16(x: Int64, y: Int64, c: color.Alpha16C)

    /*
     * 获取某区域边界的图片
     *
     * 参数 r -
     *
     * 返回值 Image
     */
    public func subImage(r: Rectangle): Image

    /*
     * 是否不透明
     *
     * 返回值 Bool
     */
    public func opaque(): Bool 

    /*
     * hash 值
     *
     * 返回值 Int64
     */
    public func hashCode(): Int64

    /*
     * 是否相等
     *
     * 返回值 Bool
     */
    public func eq(i: Image): Bool
}
```

##### class Gray

```
public class Gray <: RGBA64ImageI & ImageT {

    public init() {}

    public init(pix: collection.ArrayList<UInt8>, stride: Int64, rect: Rectangle)

    public init(r: Rectangle)

    /*
     * 获取颜色模型
     *
     * 返回值 color.Model - 颜色模式
     */
    public func colorModel(): color.Model

    /*
     * 获取图片尺寸边界
     *
     * 返回值 Type of Rectangle
     */
    public func bounds(): Rectangle

    /*
     * 获取某坐标像素颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值 Type of color.Color
     */
    public func at(x: Int64, y: Int64): color.Color

    /*
     * 获取某坐标像素64位RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值color.RGBA64C
     */
    public func rgba64At(x: Int64, y: Int64): color.RGBA64C

    /*
     * 获取某坐标像素Gray颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值color.GrayC
     */
    public func grayAt(x: Int64, y: Int64): color.GrayC

    /*
     * 获取某坐标像素信息起始位
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值 Int64
     */
    public func pixOffset(x: Int64, y: Int64): Int64

    /*
     * 设置某坐标像素颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     *
     * @since 0.29.3
     */
    public func set(x: Int64, y: Int64, c: color.Color)

    /*
     * 设置某坐标像素64位RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     */
    public func setRGBA64(x: Int64, y: Int64, c: color.RGBA64C)

    /*
     * 设置某坐标像素Gray颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     */
    public func setGray(x: Int64, y: Int64, c: color.GrayC)

    /*
     * 获取某区域边界的图片
     *
     * 参数 r -
     *
     * 返回值 Image
     */
    public func subImage(r: Rectangle): Image

    /*
     * 是否不透明
     *
     * 返回值 Bool
     */
    public func opaque(): Bool

    /*
     * hash 值
     *
     * 返回值 Int64
     */
    public func hashCode(): Int64

    /*
     * 是否相等
     *
     * 返回值 Bool
     */
    public func eq(i: Image): Bool
}
```

##### class Gray16

```
public class Gray16 <: RGBA64ImageI & ImageT {

    public init() {}

    public init(pix: collection.ArrayList<UInt8>, stride: Int64, rect: Rectangle)

    public init(r: Rectangle)

    /*
     * 获取颜色模型
     *
     * 返回值 color.Model - 颜色模式
     */
    public func colorModel(): color.Model

    /*
     * 获取图片尺寸边界
     *
     * 返回值 Type of Rectangle
     */
    public func bounds(): Rectangle 

    /*
     * 获取某坐标像素颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值 Type of color.Color
     */
    public func at(x: Int64, y: Int64): color.Color

    /*
     * 获取某坐标像素64位RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值color.RGBA64C
     */
    public func rgba64At(x: Int64, y: Int64): color.RGBA64C

    /*
     * 获取某坐标像素16位Gray颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值color.RGBA64C
     */
    public func gray16At(x: Int64, y: Int64): color.Gray16C

    /*
     * 获取某坐标像素信息起始位
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值 Int64
     */
    public func pixOffset(x: Int64, y: Int64): Int64 

    /*
     * 设置某坐标像素颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     *
     * @since 0.29.3
     */
    public func set(x: Int64, y: Int64, c: color.Color)

    /*
     * 设置某坐标像素64位RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     */
    public func setRGBA64(x: Int64, y: Int64, c: color.RGBA64C)

    /*
     * 设置某坐标像素16位Gray颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     */
    public func setGray16(x: Int64, y: Int64, c: color.Gray16C)

    /*
     * 获取某区域边界的图片
     *
     * 参数 r -
     *
     * 返回值 Image
     */
    public func subImage(r: Rectangle): Image

    /*
     * 是否不透明
     *
     * 返回值 Bool
     */
    public func opaque(): Bool

    /*
     * hash 值
     *
     * 返回值 Int64
     */
    public func hashCode(): Int64

    /*
     * 是否相等
     *
     * 返回值 Bool
     */
    public func eq(i: Image): Bool
}
```

#### class CMYK

```
public class CMYK <: RGBA64ImageI & ImageT {

    public init() {}

    public init(pix: collection.ArrayList<UInt8>, stride: Int64, rect: Rectangle)

    public init(r: Rectangle)

    /*
     * 获取颜色模型
     *
     * 返回值 color.Model - 颜色模式
     */
    public func colorModel(): color.Model

    /*
     * 获取图片尺寸边界
     *
     * 返回值 Type of Rectangle
     */
    public func bounds(): Rectangle

    /*
     * 获取某坐标像素颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值 Type of color.Color
     */
    public func at(x: Int64, y: Int64): color.Color

    /*
     * 获取某坐标像素64位RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值color.RGBA64C
     */
    public func rgba64At(x: Int64, y: Int64): color.RGBA64C

    /*
     * 获取某坐标像素CMYK颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值color.CMYK
     */
    public func cmykAt(x: Int64, y: Int64): color.CMYK

    /*
     * 获取某坐标像素信息起始位
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值 Int64
     */
    public func pixOffset(x: Int64, y: Int64): Int64

    /*
     * 设置某坐标像素颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     *
     * @since 0.29.3
     */
    public func set(x: Int64, y: Int64, c: color.Color)

    /*
     * 设置某坐标像素64位RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     */
    public func setRGBA64(x: Int64, y: Int64, c: color.RGBA64C)

    /*
     * 设置某坐标像素CMYK颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     */
    public func setCMYK(x: Int64, y: Int64, c: color.CMYK)

    /*
     * 获取某区域边界的图片
     *
     * 参数 r -
     *
     * 返回值 Image
     */
    public func subImage(r: Rectangle): Image 

    /*
     * 是否不透明
     *
     * 返回值 Bool
     */
    public func opaque(): Bool

    /*
     * hash 值
     *
     * 返回值 Int64
     */
    public func hashCode(): Int64

    /*
     * 是否相等
     *
     * 返回值 Bool
     */
    public func eq(i: Image): Bool 
}
```

#### class Paletted

```
public class Paletted <: RGBA64ImageI & ImageT & PalettedImage {

    public init() {}

    public init(pix: collection.ArrayList<UInt8>, stride: Int64, rect: Rectangle, palette: color.Palette)

    public init(r: Rectangle, palette: color.Palette)

    public init(palette: color.Palette)

    /*
     * 获取颜色模型
     *
     * 返回值 color.Model - 颜色模式
     */
    public func colorModel(): color.Model

    /*
     * 获取图片尺寸边界
     *
     * 返回值 Type of Rectangle
     */
    public func bounds(): Rectangle 

    /*
     * 获取某坐标像素颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值 Type of color.Color
     */
    public func at(x: Int64, y: Int64): color.Color

    /*
     * 获取某坐标像素64位RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值color.RGBA64C
     */
    public func rgba64At(x: Int64, y: Int64): color.RGBA64C

    /*
     * 获取某坐标像素信息起始位
     *
     * 参数 x -
     * 参数 y -
     *
     * 返回值 Int64
     */
    public func pixOffset(x: Int64, y: Int64): Int64 

    /*
     * 设置某坐标像素颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     *
     * @since 0.29.3
     */
    public func set(x: Int64, y: Int64, c: color.Color)

    /*
     * 设置某坐标像素64位RGBA颜色
     *
     * 参数 x -
     * 参数 y -
     * 参数 c -
     */
    public func setRGBA64(x: Int64, y: Int64, c: color.RGBA64C) 

    /**
     * 获取某坐标像素字节码
     *
     * 参数 x -
     * 参数 y -
     */
    public func colorIndexAt(x: Int64, y: Int64): UInt8

    /**
     * 设置某坐标像素字节码
     *
     * 参数 x -
     * 参数 y -
     * 参数 index -
     */
    public func setColorIndex(x: Int64, y: Int64, index: UInt8)

    /*
     * 获取某区域边界的图片
     *
     * 参数 r -
     *
     * 返回值 Image
     */
    public func subImage(r: Rectangle): Image 

    /*
     * 是否不透明
     *
     * 返回值 Bool
     */
    public func opaque(): Bool

    /*
     * hash 值
     *
     * 返回值 Int64
     */
    public func hashCode(): Int64

    /*
     * 是否相等
     *
     * 返回值 Bool
     */
    public func eq(i: Image): Bool
}
```

### JPEG

#### 注册 JPEG 模块

```
/*
 * 添加JPEG模块
 */
public func register(): Unit
```

#### 解码器

```
/*
 * 解码 JPEG 图片
 *
 * 参数 r - 输入流
 *
 * 返回值 Image - 图片类型
 */
public func decode(r: BufferedInputStream): Image

/*
 * 解码 JPEG 图片
 *
 * 参数 r - 输入文件流
 *
 * 返回值 Image - 图片类型
 */
public func decode(r: File): Image

/*
 * 解码 JPEG 图片
 *
 * 参数 r - 输入流
 *
 * 返回值 image.Config - 图片类型配置信息
 */
public func decodeConfig(r: BufferedInputStream): image.Config

/*
 * 解码 JPEG 图片
 *
 * 参数 r - 输入文件流
 *
 * 返回值 image.Config - 图片类型配置信息
 */
public func decodeConfig(r: File): image.Config
```

#### 编码器

```
/*
 * 编码 JPEG 图片
 *
 * 参数 w - 输入文件流
 * 参数 m - 图片颜色格式
 * 参数 o - 配置选项
 *
 * 返回值 image.Config - 图片类型配置信息
 */
public func encode(w: File, m: Image, o: ?Options)
```

### PNG

#### 添加PNG模块

```
public func register(): Unit
```

#### 解码器

```
/*
 * 解码 PNG 图片
 *
 * 参数 r - 输入流
 *
 * 返回值 Image - 图片类型
 */
public func decode(r: BufferedInputStream): Image

/*
 * 解码 PNG 图片
 *
 * 参数 r - 输入文件流
 *
 * 返回值 Image - 图片类型
 */
public func decode(r: File): Image

/*
 * 解码 PNG 图片
 *
 * 参数 r - 输入流
 *
 * 返回值 image.Config - 图片类型配置信息
 */
public func decodeConfig(r: BufferedInputStream): image.Config

/*
 * 解码 PNG 图片
 *
 * 参数 r - 输入文件流
 *
 * 返回值 image.Config - 图片类型配置信息
 */
public func decodeConfig(r: File): image.Config
```

#### 编码器

```
/*
 * 编码 PNG
 *
 * 参数 w - 输入文件流
 * 参数 m - 输入图片亚瑟格式
 */
public func encode(w: File, m: Image)
```

### GIF

#### 添加 GIF 模块

```
public func register(): Unit
```
#### GIF 解码器

```
/*
 * 解码 GIF
 *
 * 参数 w - 输入流
 *
 * 返回值 Image - 返回 图片类型
 */
public func decode(r: BufferedInputStream): Image

/*
 * 解码 GIF
 *
 * 参数 r - 输入文件流
 *
 * 返回值 Image - 返回 图片类型
 */
public func decode(r: File): Image

/*
 * 解码 GIF 所有帧图片
 *
 * 参数 r - 输入流
 *
 * 返回值 Gif - 返回 Gif 图片类型
 */
public func decodeAll(r: BufferedInputStream): Gif

/*
 * 解码 GIF 所有帧图片
 *
 * 参数 r - 输入文件流
 *
 * 返回值 Gif - 返回 Gif 图片类型
 */
public func decodeAll(r: File): Gif

/*
 * 解码 GIF 图片配置信息
 *
 * 参数 r - 输入流
 *
 * 返回值 image.Config - 返回图片类型配置
 */
public func decodeConfig(r: BufferedInputStream): image.Config

/*
 * 解码 GIF 图片配置信息
 *
 * 参数 r - 输入文件流
 *
 * 返回值 image.Config - 返回图片类型配置
 */
public func decodeConfig(r: File): image.Config
```

#### GIF 编码器

```
/*
 * 编码 GIF 
 *
 * 参数 w - 输出流
 * 参数 g - GIF 图片
 */
public func encodeAll(w: OutputStream, g: Gif)

/*
 * 编码 GIF 
 *
 * 参数 w - 输出流
 * 参数 m - 图片类型
 * 参数 o - 配置选项
 */
public func encode(w: OutputStream, m: Image, o: ?Options)
```


### BMP

#### 添加BMP模块

```
public func register(): Unit
```

#### 解码器

```
/*
 * 解码 BMP 图片
 *
 * 参数 r - 输入流
 *
 * 返回值 Image - 图片类型
 */
public func decode(r: BufferedInputStream): Image

/*
 * 解码 BMP 图片
 *
 * 参数 r - 输入文件流
 *
 * 返回值 Image - 图片类型
 */
public func decode(r: File): Image

/*
 * 解码 BMP 图片
 *
 * 参数 r - 输入流
 *
 * 返回值 image.Config - 图片类型配置信息
 */
public func decodeConfig(r: BufferedInputStream): image.Config

/*
 * 解码 BMP 图片
 *
 * 参数 r - 输入文件流
 *
 * 返回值 image.Config - 图片类型配置信息
 */
public func decodeConfig(r: File): image.Config
```

#### 编码器

```
/*
 * 编码 PNG
 *
 * 参数 w - 输入文件流
 * 参数 m - 输入图片亚瑟格式
 */
public func encode(w: File, m: Image)
```


### 图片处理API

#### 普通裁剪

```
/*
 * 普通裁剪
 *
 * 参数 src - 原始图片
 * 参数 cropWidth - 裁剪宽度
 * 参数 cropHeight - 裁剪高度
 * 参数 cropX - 裁剪起始坐标X，默认为0
 * 参数 cropY - 裁剪起始坐标Y，默认为0
 *
 * 返回值 Image - 返回处理结果
 */
public func crop(src: ImageI, cropWidth: Int64, cropHeight: Int64, cropX!: Int64, cropY!: Int64): Image 
```

#### 圆形裁剪

```
/*
 * 圆形裁剪
 *
 * 参数 src - 原始图片
 * 参数 cropRadius - 裁剪半径，默认为宽高一半的最小值
 * 参数 cropX - 裁剪原点坐标X，默认为宽度一半
 * 参数 cropY - 裁剪原点坐标Y，默认为高度一半
 *
 * 返回值 Image - 返回处理结果
 */
public func cropCircle(src: ImageI, cropRadius!: Int64, cropX!: Int64, cropY!: Int64): Image 
```

#### 圆角矩形裁剪

```
/*
 * 圆角矩形裁剪
 *
 * 参数 src - 原始图片
 * 参数 cropRadius - 圆角半径
 *
 * 返回值 Image - 返回处理结果
 */
public func cropRoundedCorner(src: ImageI, cropRadius: Int64): Image 
```

#### 亮度调节

```
/*
 * 亮度调节
 *
 * 参数 src - 原始图片
 * 参数 brightValue - 亮度调整值
 *
 * 返回值 Image - 返回处理结果
 */
public func bright(src: ImageI, brightValue: Int32): Image 
```

#### 对比度调节

```
/*
 * 对比度调节
 *
 * 参数 src - 原始图片
 * 参数 contrastValue - 对比度调整值
 * 参数 thresholdValue - 对比度调整阈值，默认为128
 *
 * 返回值 Image - 返回处理结果
 */
public func contrast(src: ImageI, contrastValue: Int32, thresholdValue!: UInt32): Image 
```

#### 缩放处理

```
/*
 * 缩放处理
 *
 * 参数 src - 原始图片
 * 参数 resizeWidth - 缩放目标宽度
 * 参数 resizeHeight - 缩放目标高度
 * 参数 resizeMode - 缩放模式
 *
 * 返回值 Image - 返回处理结果
 */
public func resize(src: ImageI, resizeWidth: Int64, resizeHeight: Int64, resizeMode: ResizeMode): Image
```

##### 缩放模式

|        枚举        | 描述                                        | 备注                                                     |
|:----------------:|:------------------------------------------|:-------------------------------------------------------|
|       Lfit       | 等比缩放，缩放图限制为指定w与h的矩形内的最大图片                 |                                                        |
|       Mfit       | 等比缩放，缩放图为延伸出指定w与h的矩形框外的最小图片               |                                                        |
|       Fill       | 将原图等比缩放为延伸出指定w与h的矩形框外的最小图片，然后将超出的部分进行居中裁剪 |                                                        |
| Pad(color.RGBAC) | 将原图缩放为指定w与h的矩形内的最大图片，然后使用指定颜色居中填充空白部分     | 枚举值需传入一个RGBA颜色值，例：Pad(color.RGBAC(255, 255, 255, 255)) |
|      Fixed       | 固定宽高，强制缩放                                 |                                                        |


#### 中心旋转

```
/*
 * 中心旋转
 *
 * 参数 src - 原始图片
 * 参数 rotateAngle - 中心旋转角度
 *
 * 返回值 Image - 返回处理结果
 */
public func rotate(src: ImageI, rotateAngle: Int64): Image
```


#### 锐化处理

```
/*
 * 锐化处理
 *
 * 参数 src - 原始图片
 * 参数 sharpenValue - 锐化处理值
 * 参数 sharpenThreshold - 锐化处理阈值，默认为15
 * 参数 filter - 锐化处理滤波器，默认使用3×3高斯滤波器
 *
 * 返回值 Image - 返回处理结果
 */
public func sharpen(src: ImageI, sharpenValue: UInt32, sharpenThreshold!: UInt32, filter!: SharpenFilter): Image 
```

##### 锐化处理滤波器

```
/**
 * 锐化处理滤波器
 * @author changeden
 */
public type SharpenFilter = Array<Array<Int32>> // 锐化滤波器尺寸应为n×m，且n和m大于1，且皆为单数，如3×3
```

##### 默认高斯滤波器

```
/**
 * 3×3高斯滤波器
 * @author changeden
 */
public let DefaultSharpenFilter: SharpenFilter = [[1, 2, 1], [2, 4, 2], [1, 2, 1]]
```

## 示例

### JPEG格式操作

[JPEG使用案例](./doc_JPEG.md)

### PNG格式操作

[PNG使用案例](./doc_PNG.md)

### GIF格式操作

[GIF使用案例](./doc_GIF.md)

### BMP格式操作

[BMP使用案例](./doc_BMP.md)


### 图片处理操作

[图片处理使用案例](./doc_drawer.md)
