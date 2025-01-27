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
    let rgba = image.RGBA(Rectangle(0, 0, 1, 1))
    rgba.rgba64At(0, 0)
    rgba.rgba64At(1, 2)
    rgba.rgbaAt(1, 2)
    rgba.set(0, 0, color.GrayC(127))
    rgba.set(1, 2, color.GrayC(127))
    rgba.opaque()
    rgba.setRGBA64(0, 0, color.RGBA64C(127, 127, 127, 127))
    rgba.setRGBA64(1, 2, color.RGBA64C(127, 127, 127, 127))
    rgba.setRGBA(1, 2, color.RGBAC(127, 127, 127, 127))
    rgba.subImage(Rectangle(0, 0, 0, 0))

    image.nilImage.colorModel()
    image.nilImage.bounds()
    image.nilImage.opaque()
    image.nilImage.eq(image.nilImage)
    image.nilImage.at(0, 0)
    image.nilImage.rgba64At(0, 0)
    image.nilImage.rgbaAt(0, 0)
    image.nilImage.pixOffset(0, 0)
    image.nilImage.set(0, 0, color.GrayC(127))
    image.nilImage.setRGBA64(0, 0, color.RGBA64C(127, 127, 127, 127))
    image.nilImage.setRGBA(0, 0, color.RGBAC(127, 127, 127, 127))

    let rgba64 = image.RGBA64(Rectangle(0, 0, 1, 1))
    rgba64.at(0, 0)
    rgba64.rgba64At(0, 0)
    rgba64.rgba64At(1, 2)
    rgba64.set(0, 0, color.GrayC(127))
    rgba64.set(1, 2, color.GrayC(127))
    rgba64.opaque()
    rgba64.setRGBA64(0, 0, color.RGBA64C(127, 127, 127, 127))
    rgba64.setRGBA64(1, 2, color.RGBA64C(127, 127, 127, 127))
    rgba64.subImage(Rectangle(0, 0, 0, 0))

    let nrgba = image.NRGBA(Rectangle(0, 0, 1, 1))
    nrgba.rgba64At(0, 0)
    nrgba.nrgbaAt(1, 2)
    nrgba.set(0, 0, color.GrayC(127))
    nrgba.opaque()
    nrgba.setRGBA64(0, 0, color.RGBA64C(127, 127, 127, 127))
    nrgba.subImage(Rectangle(0, 0, 0, 0))

    let nrgba64 = image.NRGBA64(Rectangle(0, 0, 1, 1))
    nrgba64.at(0, 0)
    nrgba64.rgba64At(0, 0)
    nrgba64.nrgba64At(0, 0)
    nrgba64.nrgba64At(1, 2)
    nrgba64.set(0, 0, color.GrayC(127))
    nrgba64.opaque()
    nrgba64.setRGBA64(0, 0, color.RGBA64C(127, 127, 127, 127))
    nrgba64.setNRGBA64(0, 0, color.NRGBA64C(127, 127, 127, 127))
    nrgba64.setNRGBA64(1, 2, color.NRGBA64C(127, 127, 127, 127))
    nrgba64.subImage(Rectangle(0, 0, 0, 0))

    let alpha = image.Alpha(Rectangle(0, 0, 1, 1))
    alpha.at(0, 0)
    alpha.rgba64At(0, 0)
    alpha.alphaAt(1, 2)
    alpha.subImage(Rectangle(0, 0, 0, 0))
    alpha.set(0, 0, color.GrayC(127))
    alpha.opaque()

    let alpha16 = image.Alpha16(Rectangle(0, 0, 1, 1))
    alpha16.at(0, 0)
    alpha16.rgba64At(0, 0)
    alpha16.alpha16At(0, 0)
    alpha16.alpha16At(1, 2)
    alpha16.subImage(Rectangle(0, 0, 0, 0))
    alpha16.set(0, 0, color.GrayC(127))
    alpha16.opaque()
    image.Alpha16(Rectangle(0, 0, 0, 0)).opaque()

    let gray = image.Gray(Rectangle(0, 0, 1, 1))
    gray.at(0, 0)
    gray.rgba64At(0, 0)
    gray.grayAt(0, 0)
    gray.grayAt(1, 2)
    gray.set(1, 2, color.GrayC(127))
    gray.setGray(1, 2, color.GrayC(127))
    gray.setRGBA64(0, 0, color.RGBA64C(127, 127, 127, 127))
    gray.setRGBA64(1, 2, color.RGBA64C(127, 127, 127, 127))
    gray.subImage(Rectangle(0, 0, 0, 0))

    let gray16 = image.Gray16(Rectangle(0, 0, 1, 1))
    gray16.at(0, 0)
    gray16.rgba64At(0, 0)
    gray16.gray16At(0, 0)
    gray16.gray16At(1, 2)
    gray16.setRGBA64(0, 0, color.RGBA64C(127, 127, 127, 127))
    gray16.subImage(Rectangle(0, 0, 0, 0))
    gray16.opaque()

    let cmyk = image.CMYK(Rectangle(0, 0, 1, 1))
    cmyk.rgba64At(0, 0)
    cmyk.cmykAt(1, 2)
    cmyk.setCMYK(0, 0, color.CMYK(127, 127, 127, 127))
    cmyk.setCMYK(1, 2, color.CMYK(127, 127, 127, 127))
    cmyk.subImage(Rectangle(0, 0, 0, 0))

    let paletted = image.Paletted(color.Palette())
    paletted.at(0, 0)
    paletted.at(1, 0)
    paletted.rgba64At(1, 2)

    let paletted0 = image.Paletted(Rectangle(0, 0, 1, 1), color.Palette(4, {_ => color.GrayC(127)}))
    paletted0.at(0, 0)
    paletted0.at(1, 0)
    paletted0.rgba64At(0, 0)
    paletted0.colorIndexAt(0, 0)
    paletted0.setColorIndex(0, 0, 1)
    paletted0.subImage(Rectangle(0, 0, 0, 0))
    paletted0.opaque()
    image.Paletted(Rectangle(0, 0, 1, 1), color.Palette(4, {_ => color.RGBAC(0, 0, 0, 0)})).opaque()

    0
}
