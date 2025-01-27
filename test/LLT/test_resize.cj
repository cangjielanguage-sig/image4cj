// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
import std.io.*
from image import image4cj.color.*
from image import image4cj.color.palette.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*

main() {
    let imgSrc = image.RGBA(Rectangle(0, 0, 48, 48))
    var imgDst = drawer.resize(imgSrc, 24, 24, ResizeMode.Lfit)
    imgDst = drawer.resize(imgSrc, 0, 0, ResizeMode.Mfit)
    imgDst = drawer.resize(imgSrc, 24, 24, ResizeMode.Mfit)
    imgDst = drawer.resize(imgSrc, 24, 24, ResizeMode.Fill)
    imgDst = drawer.resize(imgSrc, 24, 24, ResizeMode.Pad(color.RGBAC(255, 255, 255, 128)))
    imgDst = drawer.resize(imgSrc, 24, 24, ResizeMode.Fixed)

    imgDst = drawer.resize(image.RGBA64(Rectangle(0, 0, 48, 48)), 24, 24, ResizeMode.Lfit)
    imgDst = drawer.resize(image.NRGBA(Rectangle(0, 0, 48, 48)), 24, 24, ResizeMode.Lfit)
    imgDst = drawer.resize(image.NRGBA64(Rectangle(0, 0, 48, 48)), 24, 24, ResizeMode.Lfit)
    imgDst = drawer.resize(image.Gray(Rectangle(0, 0, 48, 48)), 24, 24, ResizeMode.Lfit)
    imgDst = drawer.resize(image.Gray16(Rectangle(0, 0, 48, 48)), 24, 24, ResizeMode.Lfit)
    imgDst = drawer.resize(image.YCbCr(Rectangle(0, 0, 48, 48), YCbCrSubsampleRatio444), 24, 24, ResizeMode.Lfit)
    imgDst = drawer.resize(image.YCbCr(Rectangle(0, 0, 48, 48), YCbCrSubsampleRatio422), 24, 24, ResizeMode.Lfit)
    imgDst = drawer.resize(image.YCbCr(Rectangle(0, 0, 48, 48), YCbCrSubsampleRatio420), 24, 24, ResizeMode.Lfit)
    imgDst = drawer.resize(image.YCbCr(Rectangle(0, 0, 48, 48), YCbCrSubsampleRatio440), 24, 24, ResizeMode.Lfit)
    imgDst = drawer.resize(image.YCbCr(Rectangle(0, 0, 48, 48), YCbCrSubsampleRatio411), 24, 24, ResizeMode.Lfit)
    imgDst = drawer.resize(image.YCbCr(Rectangle(0, 0, 48, 48), YCbCrSubsampleRatio410), 24, 24, ResizeMode.Lfit)
    imgDst = drawer.resize(image.CMYK(Rectangle(0, 0, 48, 48)), 24, 24, ResizeMode.Lfit)
    imgDst = drawer.resize(
        image.Paletted(Rectangle(0, 0, 48, 48), Palette(4, {
                    i =>
                    color.RGBAC(1<<i,1<<i,1<<i,1<<i)
                })),
        24,
        24,
        ResizeMode.Lfit
    )
}
