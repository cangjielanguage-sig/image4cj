// DEPENDENCE: img-jpeg-test0002.jfif
// DEPENDENCE: img-jpeg-test0003.jpg
// DEPENDENCE: img-png-test0001.png
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
import std.io.*
import std.fs.*
import std.os.posix.*
from image import image4cj.color.*
from image import image4cj.color.palette.*
from image import image4cj.*
from image import image4cj.drawer.*
from image import image4cj.internals.model.*
from image import image4cj.internals.imageutil.*
from image import jpeg.*

main() {
    var path: String = getcwd()
    jpeg.FormatError("").toString()
    jpeg.UnsupportedError("").toString()

    let imageList = [
        jpeg.decode(File("${path}/img-jpeg-test0002.jfif", Open(true, true))),
        jpeg.decode(File("${path}/img-jpeg-test0003.jpg", Open(true, true))),
        image.RGBA(Rectangle(0, 0, 4, 4)),
        image.RGBA64(Rectangle(0, 0, 4, 4)),
        image.NRGBA(Rectangle(0, 0, 4, 4)),
        image.NRGBA64(Rectangle(0, 0, 4, 4)),
        image.Alpha(Rectangle(0, 0, 4, 4)),
        image.Alpha16(Rectangle(0, 0, 4, 4)),
        image.Gray(Rectangle(0, 0, 4, 4)),
        image.Gray16(Rectangle(0, 0, 4, 4)),
        image.Paletted(Rectangle(0, 0, 4, 4), color.Palette(4, {_ => color.GrayC(127)})),
        image.CMYK(Rectangle(0, 0, 4, 4)),
        image.YCbCr(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio444),
        image.YCbCr(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio422),
        image.YCbCr(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio420),
        image.YCbCr(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio440),
        image.YCbCr(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio411),
        image.YCbCr(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio410),
        image.NYCbCrA(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio444),
        image.NYCbCrA(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio422),
        image.NYCbCrA(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio420),
        image.NYCbCrA(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio440),
        image.NYCbCrA(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio411),
        image.NYCbCrA(Rectangle(0, 0, 4, 4), YCbCrSubsampleRatio410)
    ]

    let testFilePath = "./test-jpeg-img"
    func testDecode() {
        var imgFile = File(testFilePath, Open(true, true))
        if (imgFile.canRead()) {
            jpeg.decode(imgFile)
        }
        imgFile.close()
        imgFile = File(testFilePath, Open(true, true))
        if (imgFile.canRead()) {
            jpeg.decodeConfig(imgFile)
        }
        imgFile.close()
    }
    for (img in imageList) {
        try {
            var imgFile = File(testFilePath, CreateOrTruncate(true))
            if (imgFile.canWrite()) {
                jpeg.encode(imgFile, img, None)
            }
            imgFile.close()
            testDecode()
            imgFile = File(testFilePath, CreateOrTruncate(true))
            if (imgFile.canWrite()) {
                jpeg.encode(imgFile, img, jpeg.Options(100))
            }
            imgFile.close()
            testDecode()
            imgFile = File(testFilePath, CreateOrTruncate(true))
            if (imgFile.canWrite()) {
                jpeg.encode(imgFile, img, jpeg.Options(1))
            }
            imgFile.close()
            testDecode()
        } catch (e: Exception) {
            // e.printStackTrace()
        }
    }
    File.delete(testFilePath)

    try {
        let _ = jpeg.decode(File("${path}/img-png-test0001.png", Open(true, true)))
    } catch (e: Exception) {
        // e.printStackTrace()
    }
    0
}
