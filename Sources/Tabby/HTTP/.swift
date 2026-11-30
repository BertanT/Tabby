//
//  HTTPContentType.swift
//  Tabby
//
//  Created by M. Bertan Tarakçıoğlu on 6/27/26.
//

// Taken mostly from: https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/MIME_types/Common_types
/// A friendly abstraction of some of the most common MIME types found in the Content-Type header of HTTP Requests.
/// To instantiate a content type not already included, you can extend this struct of use the rawValue initializer!
public struct HTTPContentType: RawRepresentable, Sendable, Hashable, ExpressibleByStringLiteral {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public init(stringLiteral value: String) {
        self.rawValue = value
    }

    // MARK: - Application

    /// AbiWord document (.abw)
    public static let abiWord = HTTPContentType(rawValue: "application/x-abiword")

    /// Archive document — multiple files embedded (.arc)
    public static let arc = HTTPContentType(rawValue: "application/x-freearc")

    /// Amazon Kindle eBook format (.azw)
    public static let amazonKindle = HTTPContentType(rawValue: "application/vnd.amazon.ebook")

    /// Any kind of binary data (.bin)
    public static let octetStream = HTTPContentType(rawValue: "application/octet-stream")

    /// BZip archive (.bz)
    public static let bzip = HTTPContentType(rawValue: "application/x-bzip")

    /// BZip2 archive (.bz2)
    public static let bzip2 = HTTPContentType(rawValue: "application/x-bzip2")

    /// CD audio (.cda)
    public static let cda = HTTPContentType(rawValue: "application/x-cdf")

    /// C-Shell script (.csh)
    public static let csh = HTTPContentType(rawValue: "application/x-csh")

    /// Microsoft Word (.doc)
    public static let msWord = HTTPContentType(rawValue: "application/msword")

    /// Microsoft Word OpenXML (.docx)
    public static let docx = HTTPContentType(rawValue: "application/vnd.openxmlformats-officedocument.wordprocessingml.document")

    /// MS Embedded OpenType fonts (.eot)
    public static let embeddedOpenType = HTTPContentType(rawValue: "application/vnd.ms-fontobject")

    /// Electronic publication (.epub)
    public static let epub = HTTPContentType(rawValue: "application/epub+zip")

    /// GZip compressed archive (.gz)
    public static let gzip = HTTPContentType(rawValue: "application/gzip")

    /// Java Archive (.jar)
    public static let jar = HTTPContentType(rawValue: "application/java-archive")

    /// JSON format (.json)
    public static let json = HTTPContentType(rawValue: "application/json")

    /// JSON-LD format (.jsonld)
    public static let jsonLD = HTTPContentType(rawValue: "application/ld+json")

    /// Apple Installer Package (.pkg)
    public static let appleInstallerPackage = HTTPContentType(rawValue: "application/vnd.apple.installer+xml")

    /// OpenDocument presentation (.odp)
    public static let openDocumentPresentation = HTTPContentType(rawValue: "application/vnd.oasis.opendocument.presentation")

    /// OpenDocument spreadsheet (.ods)
    public static let openDocumentSpreadsheet = HTTPContentType(rawValue: "application/vnd.oasis.opendocument.spreadsheet")

    /// OpenDocument text (.odt)
    public static let openDocumentText = HTTPContentType(rawValue: "application/vnd.oasis.opendocument.text")

    /// Ogg (.ogx)
    public static let ogg = HTTPContentType(rawValue: "application/ogg")

    /// Adobe PDF (.pdf)
    public static let pdf = HTTPContentType(rawValue: "application/pdf")

    /// Hypertext Preprocessor — PHP (.php)
    public static let php = HTTPContentType(rawValue: "application/x-httpd-php")

    /// Microsoft PowerPoint (.ppt)
    public static let msPowerPoint = HTTPContentType(rawValue: "application/vnd.ms-powerpoint")

    /// Microsoft PowerPoint OpenXML (.pptx)
    public static let pptx = HTTPContentType(rawValue: "application/vnd.openxmlformats-officedocument.presentationml.presentation")

    /// RAR archive (.rar)
    public static let rar = HTTPContentType(rawValue: "application/vnd.rar")

    /// Rich Text Format (.rtf)
    public static let rtf = HTTPContentType(rawValue: "application/rtf")

    /// Bourne shell script (.sh)
    public static let sh = HTTPContentType(rawValue: "application/x-sh")

    /// Tape Archive (.tar)
    public static let tar = HTTPContentType(rawValue: "application/x-tar")

    /// Microsoft Visio (.vsd)
    public static let visio = HTTPContentType(rawValue: "application/vnd.visio")

    /// Web application manifest (.webmanifest)
    public static let webManifest = HTTPContentType(rawValue: "application/manifest+json")

    /// XHTML (.xhtml)
    public static let xhtml = HTTPContentType(rawValue: "application/xhtml+xml")

    /// Microsoft Excel (.xls)
    public static let msExcel = HTTPContentType(rawValue: "application/vnd.ms-excel")

    /// Microsoft Excel OpenXML (.xlsx)
    public static let xlsx = HTTPContentType(rawValue: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")

    /// XML — recommended MIME type per RFC 7303 (.xml)
    public static let xml = HTTPContentType(rawValue: "application/xml")

    /// XUL (.xul)
    public static let xul = HTTPContentType(rawValue: "application/vnd.mozilla.xul+xml")

    /// ZIP archive (.zip)
    public static let zip = HTTPContentType(rawValue: "application/zip")

    /// 7-zip archive (.7z)
    public static let sevenZip = HTTPContentType(rawValue: "application/x-7z-compressed")

    // MARK: - Audio

    /// AAC audio (.aac)
    public static let aac = HTTPContentType(rawValue: "audio/aac")

    /// MIDI audio (.mid, .midi)
    public static let midi = HTTPContentType(rawValue: "audio/midi")

    /// MP3 audio (.mp3)
    public static let mp3 = HTTPContentType(rawValue: "audio/mpeg")

    /// Ogg audio (.oga, .opus)
    public static let oggAudio = HTTPContentType(rawValue: "audio/ogg")

    /// Waveform audio (.wav)
    public static let wav = HTTPContentType(rawValue: "audio/wav")

    /// WEBM audio (.weba)
    public static let webmAudio = HTTPContentType(rawValue: "audio/webm")

    /// 3GPP audio — use only if the container does not contain video (.3gp)
    public static let threeGPAudio = HTTPContentType(rawValue: "audio/3gpp")

    /// 3GPP2 audio — use only if the container does not contain video (.3g2)
    public static let threeGP2Audio = HTTPContentType(rawValue: "audio/3gpp2")

    // MARK: - Font

    /// OpenType font (.otf)
    public static let openTypeFont = HTTPContentType(rawValue: "font/otf")

    /// TrueType font (.ttf)
    public static let trueTypeFont = HTTPContentType(rawValue: "font/ttf")

    /// Web Open Font Format (.woff)
    public static let woff = HTTPContentType(rawValue: "font/woff")

    /// Web Open Font Format 2 (.woff2)
    public static let woff2 = HTTPContentType(rawValue: "font/woff2")

    // MARK: - Image

    /// Animated PNG (.apng)
    public static let apng = HTTPContentType(rawValue: "image/apng")

    /// AVIF image (.avif)
    public static let avif = HTTPContentType(rawValue: "image/avif")

    /// Windows Bitmap Graphics (.bmp)
    public static let bmp = HTTPContentType(rawValue: "image/bmp")

    /// Graphics Interchange Format (.gif)
    public static let gif = HTTPContentType(rawValue: "image/gif")

    /// Icon format (.ico)
    public static let ico = HTTPContentType(rawValue: "image/vnd.microsoft.icon")

    /// JPEG image (.jpeg, .jpg)
    public static let jpeg = HTTPContentType(rawValue: "image/jpeg")

    /// Portable Network Graphics (.png)
    public static let png = HTTPContentType(rawValue: "image/png")

    /// Scalable Vector Graphics (.svg)
    public static let svg = HTTPContentType(rawValue: "image/svg+xml")

    /// Tagged Image File Format (.tif, .tiff)
    public static let tiff = HTTPContentType(rawValue: "image/tiff")

    /// WEBP image (.webp)
    public static let webp = HTTPContentType(rawValue: "image/webp")

    // MARK: - Text

    /// Cascading Style Sheets (.css)
    public static let css = HTTPContentType(rawValue: "text/css")

    /// Comma-separated values (.csv)
    public static let csv = HTTPContentType(rawValue: "text/csv")

    /// HTML (.htm, .html)
    public static let html = HTTPContentType(rawValue: "text/html")

    /// iCalendar format (.ics)
    public static let iCalendar = HTTPContentType(rawValue: "text/calendar")

    /// JavaScript (.js, .mjs)
    public static let javascript = HTTPContentType(rawValue: "text/javascript")

    /// Markdown (.md)
    public static let markdown = HTTPContentType(rawValue: "text/markdown")

    /// Plain text (.txt)
    public static let plainText = HTTPContentType(rawValue: "text/plain")

    // MARK: - Model (3D)

    /// 3D Manufacturing Format (.3mf)
    public static let threeMF = HTTPContentType(rawValue: "model/3mf")

    /// glTF JSON 3D scene (.gltf)
    public static let gltf = HTTPContentType(rawValue: "model/gltf+json")

    /// glTF binary 3D scene (.glb)
    public static let glb = HTTPContentType(rawValue: "model/gltf-binary")

    /// IGES CAD format (.igs, .iges)
    public static let iges = HTTPContentType(rawValue: "model/iges")

    /// Wavefront OBJ 3D model (.obj)
    public static let obj = HTTPContentType(rawValue: "model/obj")

    /// Wavefront MTL material library (.mtl)
    public static let mtl = HTTPContentType(rawValue: "model/mtl")

    /// STEP XML 3D model (.stpx)
    public static let stepXML = HTTPContentType(rawValue: "model/step+xml")

    /// STEP ZIP archive (.stpz)
    public static let stepZIP = HTTPContentType(rawValue: "model/step+zip")

    /// Stereolithography 3D model (.stl)
    public static let stl = HTTPContentType(rawValue: "model/stl")

    /// COLLADA 3D asset exchange (.dae)
    public static let collada = HTTPContentType(rawValue: "model/vnd.collada+xml")

    /// Universal Scene Description ZIP (.usdz)
    public static let usdz = HTTPContentType(rawValue: "model/vnd.usdz+zip")

    /// VRML virtual reality model (.wrl, .vrml)
    public static let vrml = HTTPContentType(rawValue: "model/vrml")

    /// X3D XML 3D scene (.x3d)
    public static let x3d = HTTPContentType(rawValue: "model/x3d+xml")

    // MARK: - Macintosh Stuff

    /// Apple Pages word processing document (.pages)
    public static let applePages = HTTPContentType(rawValue: "application/vnd.apple.pages")

    /// Apple Numbers spreadsheet (.numbers)
    public static let appleNumbers = HTTPContentType(rawValue: "application/vnd.apple.numbers")

    /// Apple Keynote presentation (.key)
    public static let appleKeynote = HTTPContentType(rawValue: "application/vnd.apple.keynote")

    /// Apple Wallet pass (.pkpass)
    public static let applePassKit = HTTPContentType(rawValue: "application/vnd.apple.pkpass")

    /// Apple HLS playlist — HTTP Live Streaming (.m3u8)
    public static let appleHLS = HTTPContentType(rawValue: "application/vnd.apple.mpegurl")

    /// Apple Installer Package (.pkg)
    public static let appleInstallerPackageAlias = HTTPContentType(rawValue: "application/vnd.apple.installer+xml")

    // MARK: - Video

    /// AVI video (.avi)
    public static let avi = HTTPContentType(rawValue: "video/x-msvideo")

    /// MP4 video (.mp4)
    public static let mp4 = HTTPContentType(rawValue: "video/mp4")

    /// MPEG video (.mpeg)
    public static let mpeg = HTTPContentType(rawValue: "video/mpeg")

    /// Ogg video (.ogv)
    public static let oggVideo = HTTPContentType(rawValue: "video/ogg")

    /// MPEG transport stream (.ts)
    public static let mpegTransportStream = HTTPContentType(rawValue: "video/mp2t")

    /// WEBM video (.webm)
    public static let webmVideo = HTTPContentType(rawValue: "video/webm")

    /// 3GPP audio/video container (.3gp)
    public static let threeGP = HTTPContentType(rawValue: "video/3gpp")

    /// 3GPP2 audio/video container (.3g2)
    public static let threeGP2 = HTTPContentType(rawValue: "video/3gpp2")
}
