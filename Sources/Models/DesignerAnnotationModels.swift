import AppKit
import SwiftUI
import CoreImage

// MARK: - Annotation Tool Types
public enum AnnotationTool: String, CaseIterable, Identifiable {
    case pointer = "Pointer"
    case pan = "Hand"
    case crop = "Crop"
    case arrow = "Arrow"
    case text = "Text"
    case numberedPin = "Numbered Pin"
    case pencil = "Highlighter"
    case rectangle = "Rectangle"
    case blur = "Blur"
    case spotlight = "Spotlight"
    case distance = "Dimension"
    case grabText = "Grab Text"

    public var id: String { rawValue }

    /// Everyday approachable tools shown in the primary center toolbar.
    public static var primaryToolbarTools: [AnnotationTool] {
        [.pointer, .crop, .arrow, .text, .numberedPin, .pencil, .rectangle, .blur, .spotlight]
    }

    public var icon: String {
        switch self {
        case .pointer: return "cursorarrow"
        case .pan: return "hand.raised"
        case .crop: return "crop"
        case .arrow: return "arrow.up.right"
        case .text: return "textformat"
        case .numberedPin: return "1.circle"
        case .pencil: return "highlighter"
        case .rectangle: return "rectangle"
        case .blur: return "checkerboard.rectangle"
        case .spotlight: return "scope"
        case .distance: return "ruler"
        case .grabText: return "text.viewfinder"
        }
    }

    public var tooltip: String {
        switch self {
        case .pointer: return "Select & Move (V)"
        case .pan: return "Pan Canvas (H / Space)"
        case .crop: return "Crop Image (K)"
        case .arrow: return "Arrow Callout (A)"
        case .text: return "Text Note (T)"
        case .numberedPin: return "Step Counter ① (N)"
        case .pencil: return "Marker Highlight (P)"
        case .rectangle: return "Box / Card (R)"
        case .blur: return "Hide / Blur Info (B)"
        case .spotlight: return "Spotlight Highlight (S)"
        case .distance: return "Measure Spacing (D)"
        case .grabText: return "Grab Text Area (G)"
        }
    }
}

// MARK: - Window Framing, Cutout & Background Studio Models

public enum WindowFrameStyle: String, CaseIterable, Identifiable {
    case none = "Raw"
    case card = "Card"
    case macOSWindow = "Window"

    public var id: String { rawValue }
}

public enum BackdropType: String, CaseIterable, Identifiable {
    case none = "None"
    case photo = "Wallpaper"
    case gradient = "Gradient"
    case solid = "Color"
    case gif = "GIF"

    public var id: String { rawValue }
}

public struct MacWallpaperPreset: Identifiable, Equatable {
    public let id: String
    public let name: String
    public let fileURL: URL

    public init(id: String, name: String, fileURL: URL) {
        self.id = id
        self.name = name
        self.fileURL = fileURL
    }
}

public enum BackdropAspectRatio: String, CaseIterable, Identifiable {
    case auto = "Auto"
    case ratio16x9 = "16:9"
    case ratio4x3 = "4:3"
    case ratio1x1 = "1:1"

    public var id: String { rawValue }

    public var ratioValue: CGFloat? {
        switch self {
        case .auto: return nil
        case .ratio16x9: return 16.0 / 9.0
        case .ratio4x3: return 4.0 / 3.0
        case .ratio1x1: return 1.0
        }
    }
}

public struct BackdropGradientPreset: Identifiable {
    public let id: String
    public let name: String
    public let startColor: NSColor
    public let endColor: NSColor

    public var swiftUIStart: Color { Color(startColor) }
    public var swiftUIEnd: Color { Color(endColor) }

    public static let all: [BackdropGradientPreset] = [
        BackdropGradientPreset(
            id: "coastal",
            name: "Coastal Mist",
            startColor: NSColor(red: 0.72, green: 0.85, blue: 0.96, alpha: 1.0),
            endColor: NSColor(red: 0.88, green: 0.89, blue: 0.96, alpha: 1.0)
        ),
        BackdropGradientPreset(
            id: "dusk",
            name: "Sonoma Dusk",
            startColor: NSColor(red: 0.25, green: 0.38, blue: 0.65, alpha: 1.0),
            endColor: NSColor(red: 0.52, green: 0.44, blue: 0.68, alpha: 1.0)
        ),
        BackdropGradientPreset(
            id: "warm",
            name: "Warm Sand",
            startColor: NSColor(red: 0.96, green: 0.85, blue: 0.78, alpha: 1.0),
            endColor: NSColor(red: 0.93, green: 0.75, blue: 0.72, alpha: 1.0)
        ),
        BackdropGradientPreset(
            id: "mint",
            name: "Mint Glass",
            startColor: NSColor(red: 0.74, green: 0.93, blue: 0.88, alpha: 1.0),
            endColor: NSColor(red: 0.76, green: 0.87, blue: 0.96, alpha: 1.0)
        ),
        BackdropGradientPreset(
            id: "sunset",
            name: "Peach Horizon",
            startColor: NSColor(red: 0.98, green: 0.73, blue: 0.58, alpha: 1.0),
            endColor: NSColor(red: 0.89, green: 0.49, blue: 0.61, alpha: 1.0)
        ),
        BackdropGradientPreset(
            id: "ink",
            name: "Studio Dark",
            startColor: NSColor(red: 0.14, green: 0.16, blue: 0.21, alpha: 1.0),
            endColor: NSColor(red: 0.08, green: 0.09, blue: 0.12, alpha: 1.0)
        )
    ]
}

public struct GIFLoopPreset: Identifiable {
    public let id: String
    public let name: String
    public let colorA: NSColor
    public let colorB: NSColor
    public let colorC: NSColor

    public static let all: [GIFLoopPreset] = [
        GIFLoopPreset(
            id: "aurora",
            name: "Aurora",
            colorA: NSColor(red: 0.16, green: 0.28, blue: 0.46, alpha: 1.0),
            colorB: NSColor(red: 0.10, green: 0.14, blue: 0.24, alpha: 1.0),
            colorC: NSColor(red: 0.24, green: 0.68, blue: 0.72, alpha: 1.0)
        ),
        GIFLoopPreset(
            id: "warmLoop",
            name: "Warm Glow",
            colorA: NSColor(red: 0.94, green: 0.82, blue: 0.76, alpha: 1.0),
            colorB: NSColor(red: 0.84, green: 0.74, blue: 0.88, alpha: 1.0),
            colorC: NSColor(red: 0.99, green: 0.72, blue: 0.56, alpha: 1.0)
        ),
        GIFLoopPreset(
            id: "skyDrift",
            name: "Sky Drift",
            colorA: NSColor(red: 0.56, green: 0.78, blue: 0.96, alpha: 1.0),
            colorB: NSColor(red: 0.80, green: 0.88, blue: 0.98, alpha: 1.0),
            colorC: NSColor(red: 0.40, green: 0.62, blue: 0.98, alpha: 1.0)
        )
    ]
}

public struct BackdropConfig: Equatable {
    public var frameStyle: WindowFrameStyle = .none
    public var backdropType: BackdropType = .none
    public var gradientId: String = "coastal"
    public var solidColor: NSColor = NSColor(red: 0.92, green: 0.93, blue: 0.96, alpha: 1.0)
    public var wallpaperId: String? = nil
    public var customPhoto: NSImage? = nil
    public var blurPhotoBackdrop: Bool = false
    public var gifPresetId: String = "aurora"
    public var customGifURL: URL? = nil
    public var padding: CGFloat = 48.0
    public var cornerRadius: CGFloat = 14.0
    public var shadowIntensity: Double = 0.60
    public var aspectRatio: BackdropAspectRatio = .auto
    public var windowTitle: String = ""
    public var useDarkWindowChrome: Bool = false
    public var removeSubjectBackground: Bool = false

    public init() {}

    public static func == (lhs: BackdropConfig, rhs: BackdropConfig) -> Bool {
        lhs.frameStyle == rhs.frameStyle &&
        lhs.backdropType == rhs.backdropType &&
        lhs.gradientId == rhs.gradientId &&
        lhs.solidColor.hexString == rhs.solidColor.hexString &&
        lhs.wallpaperId == rhs.wallpaperId &&
        lhs.customPhoto === rhs.customPhoto &&
        lhs.blurPhotoBackdrop == rhs.blurPhotoBackdrop &&
        lhs.gifPresetId == rhs.gifPresetId &&
        lhs.customGifURL == rhs.customGifURL &&
        lhs.padding == rhs.padding &&
        lhs.cornerRadius == rhs.cornerRadius &&
        lhs.shadowIntensity == rhs.shadowIntensity &&
        lhs.aspectRatio == rhs.aspectRatio &&
        lhs.windowTitle == rhs.windowTitle &&
        lhs.useDarkWindowChrome == rhs.useDarkWindowChrome &&
        lhs.removeSubjectBackground == rhs.removeSubjectBackground
    }
}

// MARK: - Tool-Specific Styles
public enum ArrowStyle: String, CaseIterable, Identifiable {
    case tapered = "Tapered Callout"
    case filledSingle = "Solid Arrow"
    case openChevron = "Thin Chevron"
    case doubleEnded = "Two-Way Arrow"
    case blockSticker = "Sticker Block"
    case curved3D = "Curved 3D"
    case markerBrush = "Marker Brush"
    case curvedBrush = "Curved Brush"

    public var id: String { rawValue }
}

public enum TextStyle: String, CaseIterable, Identifiable {
    case plain = "Plain Text"
    case card = "Badge Pill"
    case quoteBubble = "Speech Quote"

    public var id: String { rawValue }
}

public enum RectFillMode: String, CaseIterable, Identifiable {
    case stroke = "Stroke"
    case tinted = "Tinted"
    case solid = "Solid"

    public var id: String { rawValue }
}

// MARK: - Curated Palette Presets
public struct DesignerColorPreset: Identifiable {
    public let id: String
    public let name: String
    public let hex: String
    public let nsColor: NSColor
    public let color: Color

    public init(name: String, hex: String) {
        self.id = hex
        self.name = name
        self.hex = hex
        self.nsColor = NSColor(hex: hex) ?? .white
        self.color = Color(self.nsColor)
    }

    public static let curated: [DesignerColorPreset] = [
        DesignerColorPreset(name: "White", hex: "#FFFFFF"),
        DesignerColorPreset(name: "Charcoal", hex: "#1C1C1E"),
        DesignerColorPreset(name: "Cobalt Blue", hex: "#0A84FF"),
        DesignerColorPreset(name: "Coral Red", hex: "#FF453A"),
        DesignerColorPreset(name: "Amber", hex: "#FF9F0A"),
        DesignerColorPreset(name: "Emerald", hex: "#30D158"),
        DesignerColorPreset(name: "Violet", hex: "#BF5AF2"),
        DesignerColorPreset(name: "Pink", hex: "#FF375F")
    ]
}

// MARK: - Vector Annotation Model
public struct CanvasAnnotation: Identifiable, Equatable {
    public let id = UUID()
    public var tool: AnnotationTool
    public var startPoint: CGPoint             // In image point coords (0,0 = top-left)
    public var endPoint: CGPoint
    public var controlPoint: CGPoint? = nil    // Optional curve handle for arrows
    public var pathPoints: [CGPoint] = []
    public var text: String = ""
    public var number: Int = 1
    public var color: NSColor = NSColor(red: 10/255, green: 132/255, blue: 255/255, alpha: 1.0)

    // Customization Properties
    public var strokeWidth: CGFloat = 4.0      // Line thickness for arrow/rect/pencil, or font size for text
    public var arrowStyle: ArrowStyle = .tapered
    public var textStyle: TextStyle = .plain
    public var rectFillMode: RectFillMode = .stroke
    public var cornerRadius: CGFloat = 0.0
    public var showSizeTag: Bool = false

    public static func == (lhs: CanvasAnnotation, rhs: CanvasAnnotation) -> Bool {
        lhs.id == rhs.id &&
        lhs.tool == rhs.tool &&
        lhs.startPoint == rhs.startPoint &&
        lhs.endPoint == rhs.endPoint &&
        lhs.controlPoint == rhs.controlPoint &&
        lhs.pathPoints == rhs.pathPoints &&
        lhs.text == rhs.text &&
        lhs.number == rhs.number &&
        lhs.strokeWidth == rhs.strokeWidth &&
        lhs.arrowStyle == rhs.arrowStyle &&
        lhs.textStyle == rhs.textStyle &&
        lhs.rectFillMode == rhs.rectFillMode &&
        lhs.cornerRadius == rhs.cornerRadius &&
        lhs.showSizeTag == rhs.showSizeTag &&
        lhs.color.hexString == rhs.color.hexString
    }
}

public extension NSColor {
    var hexString: String {
        let converted = usingColorSpace(.sRGB) ?? self
        let r = Int(round(converted.redComponent * 255))
        let g = Int(round(converted.greenComponent * 255))
        let b = Int(round(converted.blueComponent * 255))
        return String(format: "#%02X%02X%02X", max(0, min(255, r)), max(0, min(255, g)), max(0, min(255, b)))
    }

    var relativeLuminance: Double {
        let c = usingColorSpace(.sRGB) ?? self
        func lin(_ v: CGFloat) -> Double {
            let d = Double(v)
            return d <= 0.03928 ? d / 12.92 : pow((d + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * lin(c.redComponent) + 0.7152 * lin(c.greenComponent) + 0.0722 * lin(c.blueComponent)
    }
}

// MARK: - Fast sRGB Pixel & UI Edge Inspection Buffer
public final class PixelInspectBuffer {
    public let pixelsWide: Int
    public let pixelsHigh: Int
    public let imagePointSize: CGSize
    private let bytesPerRow: Int
    private let rgba: [UInt8]

    public init?(image: NSImage) {
        guard let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else { return nil }
        let w = max(1, cg.width)
        let h = max(1, cg.height)
        let bpr = w * 4
        var buffer = [UInt8](repeating: 0, count: h * bpr)

        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(
            data: &buffer,
            width: w,
            height: h,
            bitsPerComponent: 8,
            bytesPerRow: bpr,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }

        ctx.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))

        self.pixelsWide = w
        self.pixelsHigh = h
        self.imagePointSize = image.size
        self.bytesPerRow = bpr
        self.rgba = buffer
    }

    private var scaleX: CGFloat {
        imagePointSize.width > 0 ? CGFloat(pixelsWide) / imagePointSize.width : 1.0
    }
    private var scaleY: CGFloat {
        imagePointSize.height > 0 ? CGFloat(pixelsHigh) / imagePointSize.height : 1.0
    }

    @inline(__always)
    public func pixelRGBA(bx: Int, by: Int) -> (r: Int, g: Int, b: Int, a: Int) {
        let cx = max(0, min(pixelsWide - 1, bx))
        let cy = max(0, min(pixelsHigh - 1, by))
        let offset = cy * bytesPerRow + cx * 4
        let r = Int(rgba[offset])
        let g = Int(rgba[offset + 1])
        let b = Int(rgba[offset + 2])
        let a = Int(rgba[offset + 3])
        if a > 0 && a < 255 {
            return (min(255, (r * 255) / a), min(255, (g * 255) / a), min(255, (b * 255) / a), a)
        }
        return (r, g, b, a)
    }

    public func sampleColor(at imagePt: CGPoint) -> (r: Int, g: Int, b: Int, hex: String)? {
        let bx = Int(round(imagePt.x * scaleX))
        let by = Int(round(imagePt.y * scaleY))
        guard bx >= 0 && bx < pixelsWide && by >= 0 && by < pixelsHigh else { return nil }
        let (r, g, b, _) = pixelRGBA(bx: bx, by: by)
        return (r, g, b, String(format: "#%02X%02X%02X", r, g, b))
    }

    public static func contrastRatio(hex1: String, hex2: String) -> Double? {
        guard let c1 = parseHex(hex1), let c2 = parseHex(hex2) else { return nil }
        let l1 = relativeLuminance(r: c1.r, g: c1.g, b: c1.b)
        let l2 = relativeLuminance(r: c2.r, g: c2.g, b: c2.b)
        return (max(l1, l2) + 0.05) / (min(l1, l2) + 0.05)
    }

    private static func parseHex(_ hex: String) -> (r: Int, g: Int, b: Int)? {
        let cleaned = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        guard cleaned.count == 6, let val = Int(cleaned, radix: 16) else { return nil }
        return ((val >> 16) & 0xFF, (val >> 8) & 0xFF, val & 0xFF)
    }

    private static func relativeLuminance(r: Int, g: Int, b: Int) -> Double {
        func lin(_ ch: Int) -> Double {
            let v = Double(ch) / 255.0
            return v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)
    }

    public func snapCoordinate(near imagePt: CGPoint, horizontal: Bool, searchRadiusPt: CGFloat = 9.0) -> CGFloat? {
        let sy = scaleY
        let sx = scaleX
        let fixedCoord = horizontal ? Int(round(imagePt.y * sy)) : Int(round(imagePt.x * sx))
        let centerCoord = horizontal ? Int(round(imagePt.x * sx)) : Int(round(imagePt.y * sy))
        let radiusPx = Int(round(searchRadiusPt * (horizontal ? sx : sy)))
        let maxBound = horizontal ? pixelsWide - 2 : pixelsHigh - 2

        var bestSignedOffset = Int.max
        var minDist = Int.max
        var maxDiff = 0

        for offset in -radiusPx...radiusPx {
            let pos = centerCoord + offset
            guard pos >= 1 && pos < maxBound else { continue }
            let cPrev = horizontal ? pixelRGBA(bx: pos - 1, by: fixedCoord) : pixelRGBA(bx: fixedCoord, by: pos - 1)
            let cCurr = horizontal ? pixelRGBA(bx: pos, by: fixedCoord) : pixelRGBA(bx: fixedCoord, by: pos)
            let diff = abs(cCurr.r - cPrev.r) + abs(cCurr.g - cPrev.g) + abs(cCurr.b - cPrev.b) + abs(cCurr.a - cPrev.a)
            if diff >= 32 {
                let d = abs(offset)
                if d < minDist || (d == minDist && diff > maxDiff) {
                    minDist = d
                    maxDiff = diff
                    bestSignedOffset = offset
                }
            }
        }

        guard bestSignedOffset != Int.max else { return nil }
        return CGFloat(centerCoord + bestSignedOffset) / (horizontal ? sx : sy)
    }

    public struct SmartSpan {
        public let originPt: CGPoint
        public let leftX: CGFloat
        public let rightX: CGFloat
        public let topY: CGFloat
        public let bottomY: CGFloat

        public var horizontalDistance: Int { Int(round(abs(rightX - leftX))) }
        public var verticalDistance: Int { Int(round(abs(bottomY - topY))) }
    }

    public func raycastSpan(at imagePt: CGPoint, maxScanPt: CGFloat = 650.0) -> SmartSpan? {
        let cx = Int(round(imagePt.x * scaleX))
        let cy = Int(round(imagePt.y * scaleY))
        guard cx >= 1 && cx < pixelsWide - 1 && cy >= 1 && cy < pixelsHigh - 1 else { return nil }

        let base = pixelRGBA(bx: cx, by: cy)
        let maxPxH = Int(maxScanPt * scaleX)
        let maxPxV = Int(maxScanPt * scaleY)
        let edgeThresh = 30

        func deviates(_ c: (r: Int, g: Int, b: Int, a: Int)) -> Bool {
            abs(c.r - base.r) + abs(c.g - base.g) + abs(c.b - base.b) + abs(c.a - base.a) >= edgeThresh
        }

        var leftPx = cx
        for step in 1...maxPxH {
            let tx = cx - step
            if tx <= 0 { leftPx = 0; break }
            if deviates(pixelRGBA(bx: tx, by: cy)) { leftPx = tx + 1; break }
            leftPx = tx
        }

        var rightPx = cx
        for step in 1...maxPxH {
            let tx = cx + step
            if tx >= pixelsWide - 1 { rightPx = pixelsWide - 1; break }
            if deviates(pixelRGBA(bx: tx, by: cy)) { rightPx = tx; break }
            rightPx = tx
        }

        var topPx = cy
        for step in 1...maxPxV {
            let ty = cy - step
            if ty <= 0 { topPx = 0; break }
            if deviates(pixelRGBA(bx: cx, by: ty)) { topPx = ty + 1; break }
            topPx = ty
        }

        var bottomPx = cy
        for step in 1...maxPxV {
            let ty = cy + step
            if ty >= pixelsHigh - 1 { bottomPx = pixelsHigh - 1; break }
            if deviates(pixelRGBA(bx: cx, by: ty)) { bottomPx = ty; break }
            bottomPx = ty
        }

        return SmartSpan(
            originPt: imagePt,
            leftX: CGFloat(leftPx) / scaleX,
            rightX: CGFloat(rightPx) / scaleX,
            topY: CGFloat(topPx) / scaleY,
            bottomY: CGFloat(bottomPx) / scaleY
        )
    }
}

// MARK: - Unified CoreGraphics Vector Renderer (Shared between Live Canvas & PNG Export)
public enum AnnotationRenderer {
    public struct Mapper {
        public let toCanvasPoint: (CGPoint) -> CGPoint
        public let scale: CGFloat
        public let imageCanvasRect: NSRect
    }

    public struct TextMetrics {
        public let bounds: CGRect
        public let textSize: CGSize
        public let fontSize: CGFloat
        public let padX: CGFloat
        public let padY: CGFloat
    }

    public static func textMetrics(text: String, fontSize rawFontSize: CGFloat, style: TextStyle, origin: CGPoint) -> TextMetrics {
        let fontSize = max(10, min(48, rawFontSize > 8 ? rawFontSize : 16))
        let displayText = (text.isEmpty ? "Text" : text)
        let font = NSFont.systemFont(ofSize: fontSize, weight: style == .plain ? .semibold : .medium)
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = max(2, round(fontSize * 0.14))
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .paragraphStyle: paragraph
        ]
        let attrString = NSAttributedString(string: displayText, attributes: attrs)
        let maxSize = CGSize(width: 520, height: 800)
        let measured = attrString.boundingRect(
            with: maxSize,
            options: [.usesLineFragmentOrigin, .usesFontLeading]
        )
        let padX: CGFloat = style == .plain ? 6 : 12
        let padY: CGFloat = style == .plain ? 3 : 7
        let textW = ceil(measured.width) + 4 // Safety slack against subpixel kerning wrap
        let textH = ceil(measured.height) + 1
        let bounds = CGRect(
            x: origin.x,
            y: origin.y,
            width: max(28, textW + padX * 2),
            height: max(22, textH + padY * 2)
        )
        return TextMetrics(bounds: bounds, textSize: CGSize(width: textW, height: textH), fontSize: fontSize, padX: padX, padY: padY)
    }

    /// Computes exact image-space bounding rect for text callouts (used uniformly for draw & hit-test).
    public static func textImageBounds(for ann: CanvasAnnotation) -> CGRect {
        return textMetrics(text: ann.text, fontSize: ann.strokeWidth, style: ann.textStyle, origin: ann.startPoint).bounds
    }

    public static func draw(
        _ ann: CanvasAnnotation,
        mapper: Mapper,
        blurredImage: NSImage?,
        auditUnit: Int,
        in ctx: CGContext
    ) {
        let vStart = mapper.toCanvasPoint(ann.startPoint)
        let vEnd = mapper.toCanvasPoint(ann.endPoint)
        let vCtrl = ann.controlPoint.map { mapper.toCanvasPoint($0) }
        let s = mapper.scale
        let ink = ann.color

        switch ann.tool {
        case .arrow:
            drawArrow(start: vStart, end: vEnd, control: vCtrl, width: max(1.5, ann.strokeWidth * s), style: ann.arrowStyle, color: ink, in: ctx)

        case .distance:
            drawDimensionRuler(ann: ann, vStart: vStart, vEnd: vEnd, scale: s, auditUnit: auditUnit, in: ctx)

        case .rectangle:
            drawRectangle(ann: ann, vStart: vStart, vEnd: vEnd, scale: s, in: ctx)

        case .text:
            drawTextCallout(ann: ann, mapper: mapper, in: ctx)

        case .numberedPin:
            drawNumberedPin(number: ann.number, center: vStart, diameter: max(18, ann.strokeWidth * 4.5 * s), color: ink, scale: s, in: ctx)

        case .pencil:
            drawHighlighter(points: ann.pathPoints.map(mapper.toCanvasPoint), width: max(4, ann.strokeWidth * s), color: ink)

        case .blur:
            let r = normalizedRect(from: vStart, to: vEnd)
            let path = NSBezierPath(roundedRect: r, xRadius: 6 * s, yRadius: 6 * s)
            if let mosaic = blurredImage {
                ctx.saveGState()
                path.addClip()
                ctx.interpolationQuality = .none
                mosaic.draw(in: mapper.imageCanvasRect)
                NSColor.labelColor.withAlphaComponent(0.05).setFill()
                path.fill()
                ctx.restoreGState()
                NSColor.labelColor.withAlphaComponent(0.14).setStroke()
                path.lineWidth = 0.8
                path.stroke()
            } else {
                NSColor.black.withAlphaComponent(0.75).setFill()
                path.fill()
            }

        case .pointer, .pan, .crop, .grabText, .spotlight:
            break
        }
    }

    /// Renders dimmed scrim with crisp clear rounded cutouts for all Spotlight annotations.
    public static func drawSpotlights(_ spotlights: [CanvasAnnotation], mapper: Mapper, in ctx: CGContext) {
        guard !spotlights.isEmpty else { return }
        let s = mapper.scale
        let bounds = mapper.imageCanvasRect

        ctx.saveGState()
        let path = NSBezierPath(rect: bounds)
        path.windingRule = .evenOdd

        var holeRects: [(NSRect, CGFloat, NSColor)] = []
        for ann in spotlights {
            let vStart = mapper.toCanvasPoint(ann.startPoint)
            let vEnd = mapper.toCanvasPoint(ann.endPoint)
            let r = normalizedRect(from: vStart, to: vEnd)
            let rad = min(max(6 * s, ann.cornerRadius * s), min(r.width, r.height) * 0.45)
            path.append(NSBezierPath(roundedRect: r, xRadius: rad, yRadius: rad))
            holeRects.append((r, rad, ann.color))
        }

        NSColor.black.withAlphaComponent(0.50).setFill()
        path.fill()

        for (r, rad, borderCol) in holeRects {
            let rim = NSBezierPath(roundedRect: r, xRadius: rad, yRadius: rad)
            borderCol.withAlphaComponent(0.90).setStroke()
            rim.lineWidth = max(1.5, 2.0 * min(1.5, s))
            rim.stroke()
        }
        ctx.restoreGState()
    }

    // MARK: - Arrow Rendering (4 Styles + Quadratic Curve Support)
    private static func drawArrow(
        start: CGPoint,
        end: CGPoint,
        control: CGPoint?,
        width: CGFloat,
        style: ArrowStyle,
        color: NSColor,
        in ctx: CGContext
    ) {
        let len = hypot(end.x - start.x, end.y - start.y)
        guard len >= 4 else { return }

        ctx.saveGState()
        // Subtle contrast shadow makes white or colored arrows legible over any UI
        ctx.setShadow(offset: CGSize(width: 0, height: -1.5), blur: 4.0, color: NSColor.black.withAlphaComponent(0.28).cgColor)

        switch style {
        case .tapered:
            // Huge pointed tip + narrow rounded tail (matching Figma / Shottr style)
            let refEnd = control ?? start
            let rawDir = CGPoint(x: end.x - refEnd.x, y: end.y - refEnd.y)
            let dLen = max(0.001, hypot(rawDir.x, rawDir.y))
            let dir = CGPoint(x: rawDir.x / dLen, y: rawDir.y / dLen)
            let perp = CGPoint(x: -dir.y, y: dir.x)

            let headLen = min(len * 0.62, max(15.0, width * 3.4))
            let neckDist = headLen * 0.76
            let neckPt = CGPoint(x: end.x - dir.x * neckDist, y: end.y - dir.y * neckDist)
            let wingBackPt = CGPoint(x: end.x - dir.x * headLen, y: end.y - dir.y * headLen)

            let wTail = max(1.1, width * 0.22)
            let wNeck = max(2.4, width * 0.85)
            let wHead = max(7.5, width * 2.45)

            // Tail direction at start
            let refStart = control ?? end
            let sVec = CGPoint(x: refStart.x - start.x, y: refStart.y - start.y)
            let sLen = max(0.001, hypot(sVec.x, sVec.y))
            let sDir = CGPoint(x: sVec.x / sLen, y: sVec.y / sLen)
            let sPerp = CGPoint(x: -sDir.y, y: sDir.x)

            let tailLeft = CGPoint(x: start.x + sPerp.x * wTail, y: start.y + sPerp.y * wTail)
            let tailRight = CGPoint(x: start.x - sPerp.x * wTail, y: start.y - sPerp.y * wTail)
            let tailBack = CGPoint(x: start.x - sDir.x * wTail * 1.4, y: start.y - sDir.y * wTail * 1.4)

            let neckLeft = CGPoint(x: neckPt.x + perp.x * wNeck, y: neckPt.y + perp.y * wNeck)
            let neckRight = CGPoint(x: neckPt.x - perp.x * wNeck, y: neckPt.y - perp.y * wNeck)
            let wingLeft = CGPoint(x: wingBackPt.x + perp.x * wHead, y: wingBackPt.y + perp.y * wHead)
            let wingRight = CGPoint(x: wingBackPt.x - perp.x * wHead, y: wingBackPt.y - perp.y * wHead)

            let path = CGMutablePath()
            path.move(to: tailLeft)
            if let c = control {
                let midW = (wTail + wNeck) * 0.5
                let mPerp = CGPoint(x: (sPerp.x + perp.x) * 0.5, y: (sPerp.y + perp.y) * 0.5)
                path.addQuadCurve(to: neckLeft, control: CGPoint(x: c.x + mPerp.x * midW, y: c.y + mPerp.y * midW))
            } else {
                path.addLine(to: neckLeft)
            }
            path.addLine(to: wingLeft)
            path.addLine(to: end)
            path.addLine(to: wingRight)
            path.addLine(to: neckRight)
            if let c = control {
                let midW = (wTail + wNeck) * 0.5
                let mPerp = CGPoint(x: (sPerp.x + perp.x) * 0.5, y: (sPerp.y + perp.y) * 0.5)
                path.addQuadCurve(to: tailRight, control: CGPoint(x: c.x - mPerp.x * midW, y: c.y - mPerp.y * midW))
            } else {
                path.addLine(to: tailRight)
            }
            path.addQuadCurve(to: tailLeft, control: tailBack)
            path.closeSubpath()

            ctx.setFillColor(color.cgColor)
            ctx.addPath(path)
            ctx.fillPath()
            if color.relativeLuminance > 0.80 {
                ctx.setShadow(offset: .zero, blur: 0, color: nil)
                ctx.setStrokeColor(NSColor.black.withAlphaComponent(0.18).cgColor)
                ctx.setLineWidth(max(0.75, width * 0.12))
                ctx.addPath(path)
                ctx.strokePath()
            }

        case .filledSingle:
            let headLen = min(len * 0.48, max(11.0, width * 2.8))
            let headHalfW = max(5.5, width * 1.45)
            let endDir = unitDir(from: control ?? start, to: end)
            let shaftEnd = CGPoint(x: end.x - endDir.x * headLen * 0.72, y: end.y - endDir.y * headLen * 0.72)

            strokeShaft(start: start, end: shaftEnd, control: control, width: width, color: color, in: ctx)
            fillTriangleHead(tip: end, dir: endDir, length: headLen, halfWidth: headHalfW, color: color, in: ctx)

        case .openChevron:
            let headLen = min(len * 0.45, max(10.0, width * 2.6))
            let endDir = unitDir(from: control ?? start, to: end)
            let endPerp = CGPoint(x: -endDir.y, y: endDir.x)

            strokeShaft(start: start, end: end, control: control, width: max(1.8, width * 0.75), color: color, in: ctx)

            let wingL = CGPoint(x: end.x - endDir.x * headLen + endPerp.x * headLen * 0.65, y: end.y - endDir.y * headLen + endPerp.y * headLen * 0.65)
            let wingR = CGPoint(x: end.x - endDir.x * headLen - endPerp.x * headLen * 0.65, y: end.y - endDir.y * headLen - endPerp.y * headLen * 0.65)

            ctx.setStrokeColor(color.cgColor)
            ctx.setLineWidth(max(1.8, width * 0.75))
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)
            ctx.move(to: wingL)
            ctx.addLine(to: end)
            ctx.addLine(to: wingR)
            ctx.strokePath()

        case .blockSticker:
            let refEnd = control ?? start
            let dir = unitDir(from: refEnd, to: end)
            let perp = CGPoint(x: -dir.y, y: dir.x)
            let headLen = min(len * 0.56, max(20.0, width * 3.8))
            let neckDist = headLen * 0.85
            let neckPt = CGPoint(x: end.x - dir.x * neckDist, y: end.y - dir.y * neckDist)
            let wingPt = CGPoint(x: end.x - dir.x * headLen, y: end.y - dir.y * headLen)

            let wTail = max(6.0, width * 1.45)
            let wNeck = max(4.5, width * 1.15)
            let wHead = max(13.0, width * 3.1)

            let path = CGMutablePath()
            path.move(to: CGPoint(x: start.x + perp.x * wTail, y: start.y + perp.y * wTail))
            path.addLine(to: CGPoint(x: neckPt.x + perp.x * wNeck, y: neckPt.y + perp.y * wNeck))
            path.addLine(to: CGPoint(x: wingPt.x + perp.x * wHead, y: wingPt.y + perp.y * wHead))
            path.addLine(to: end)
            path.addLine(to: CGPoint(x: wingPt.x - perp.x * wHead, y: wingPt.y - perp.y * wHead))
            path.addLine(to: CGPoint(x: neckPt.x - perp.x * wNeck, y: neckPt.y - perp.y * wNeck))
            path.addLine(to: CGPoint(x: start.x - perp.x * wTail, y: start.y - perp.y * wTail))
            path.closeSubpath()

            ctx.setLineJoin(.round)
            ctx.setLineCap(.round)
            ctx.setStrokeColor(NSColor.white.cgColor)
            ctx.setLineWidth(max(4.0, width * 0.9))
            ctx.addPath(path)
            ctx.strokePath()

            ctx.setShadow(offset: .zero, blur: 0, color: nil)
            ctx.setFillColor(color.cgColor)
            ctx.addPath(path)
            ctx.fillPath()

        case .curved3D:
            let mid = CGPoint(x: (start.x + end.x) * 0.5, y: (start.y + end.y) * 0.5)
            let baseDir = unitDir(from: start, to: end)
            let basePerp = CGPoint(x: -baseDir.y, y: baseDir.x)
            let curveCtrl = control ?? CGPoint(x: mid.x + basePerp.x * len * 0.24, y: mid.y + basePerp.y * len * 0.24)

            let dir = unitDir(from: curveCtrl, to: end)
            let perp = CGPoint(x: -dir.y, y: dir.x)
            let headLen = min(len * 0.45, max(16.0, width * 3.4))
            let neckPt = CGPoint(x: end.x - dir.x * headLen * 0.80, y: end.y - dir.y * headLen * 0.80)
            let wingPt = CGPoint(x: end.x - dir.x * headLen, y: end.y - dir.y * headLen)

            let wTail = max(1.0, width * 0.18)
            let wNeck = max(4.5, width * 1.1)
            let wHead = max(11.0, width * 2.65)

            let sDir = unitDir(from: start, to: curveCtrl)
            let sPerp = CGPoint(x: -sDir.y, y: sDir.x)
            let mPerp = CGPoint(x: (sPerp.x + perp.x) * 0.5, y: (sPerp.y + perp.y) * 0.5)
            let midW = (wTail + wNeck) * 0.5

            let path = CGMutablePath()
            path.move(to: CGPoint(x: start.x + sPerp.x * wTail, y: start.y + sPerp.y * wTail))
            path.addQuadCurve(to: CGPoint(x: neckPt.x + perp.x * wNeck, y: neckPt.y + perp.y * wNeck), control: CGPoint(x: curveCtrl.x + mPerp.x * midW, y: curveCtrl.y + mPerp.y * midW))
            path.addLine(to: CGPoint(x: wingPt.x + perp.x * wHead, y: wingPt.y + perp.y * wHead))
            path.addLine(to: end)
            path.addLine(to: CGPoint(x: wingPt.x - perp.x * wHead, y: wingPt.y - perp.y * wHead))
            path.addLine(to: CGPoint(x: neckPt.x - perp.x * wNeck, y: neckPt.y - perp.y * wNeck))
            path.addQuadCurve(to: CGPoint(x: start.x - sPerp.x * wTail, y: start.y - sPerp.y * wTail), control: CGPoint(x: curveCtrl.x - mPerp.x * midW, y: curveCtrl.y - mPerp.y * midW))
            path.closeSubpath()

            ctx.saveGState()
            ctx.translateBy(x: 0, y: -max(2.0, width * 0.45))
            ctx.setFillColor(color.blended(withFraction: 0.35, of: .black)?.cgColor ?? color.cgColor)
            ctx.addPath(path)
            ctx.fillPath()
            ctx.restoreGState()

            ctx.setFillColor(color.cgColor)
            ctx.addPath(path)
            ctx.fillPath()

        case .markerBrush:
            let headLen = min(len * 0.45, max(16.0, width * 3.4))
            let endDir = unitDir(from: control ?? start, to: end)
            let endPerp = CGPoint(x: -endDir.y, y: endDir.x)
            let shaftEnd = CGPoint(x: end.x - endDir.x * headLen * 0.72, y: end.y - endDir.y * headLen * 0.72)

            for offset in [-0.32, 0.0, 0.32] {
                let off = CGPoint(x: endPerp.x * width * offset, y: endPerp.y * width * offset)
                let s = CGPoint(x: start.x + off.x, y: start.y + off.y)
                let e = CGPoint(x: shaftEnd.x + off.x * 0.7, y: shaftEnd.y + off.y * 0.7)
                let alpha: CGFloat = offset == 0 ? 0.95 : 0.65
                strokeShaft(start: s, end: e, control: control, width: max(1.5, width * (offset == 0 ? 0.85 : 0.45)), color: color.withAlphaComponent(alpha), in: ctx)
            }
            fillTriangleHead(tip: end, dir: endDir, length: headLen, halfWidth: max(8.5, width * 2.1), color: color, in: ctx)

        case .curvedBrush:
            let mid = CGPoint(x: (start.x + end.x) * 0.5, y: (start.y + end.y) * 0.5)
            let baseDir = unitDir(from: start, to: end)
            let basePerp = CGPoint(x: -baseDir.y, y: baseDir.x)
            let curveCtrl = control ?? CGPoint(x: mid.x + basePerp.x * len * 0.22, y: mid.y + basePerp.y * len * 0.22)
            let endDir = unitDir(from: curveCtrl, to: end)
            let endPerp = CGPoint(x: -endDir.y, y: endDir.x)
            let headLen = min(len * 0.42, max(14.0, width * 3.0))

            for offset in [-0.28, 0.0, 0.28] {
                let off = CGPoint(x: endPerp.x * width * offset, y: endPerp.y * width * offset)
                let s = CGPoint(x: start.x + off.x * 0.6, y: start.y + off.y * 0.6)
                let e = CGPoint(x: end.x + off.x * 0.5, y: end.y + off.y * 0.5)
                let alpha: CGFloat = offset == 0 ? 0.95 : 0.60
                strokeShaft(start: s, end: e, control: curveCtrl, width: max(1.5, width * (offset == 0 ? 0.85 : 0.40)), color: color.withAlphaComponent(alpha), in: ctx)
            }

            let chev = CGMutablePath()
            let wing1 = CGPoint(x: end.x - endDir.x * headLen + endPerp.x * headLen * 0.68, y: end.y - endDir.y * headLen + endPerp.y * headLen * 0.68)
            let wing2 = CGPoint(x: end.x - endDir.x * headLen - endPerp.x * headLen * 0.68, y: end.y - endDir.y * headLen - endPerp.y * headLen * 0.68)
            chev.move(to: wing1)
            chev.addLine(to: end)
            chev.addLine(to: wing2)
            ctx.setStrokeColor(color.cgColor)
            ctx.setLineWidth(max(2.0, width * 0.9))
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)
            ctx.addPath(chev)
            ctx.strokePath()

        case .doubleEnded:
            let headLen = min(len * 0.36, max(10.0, width * 2.6))
            let headHalfW = max(5.0, width * 1.4)
            let endDir = unitDir(from: control ?? start, to: end)
            let startDir = unitDir(from: control ?? end, to: start)

            let shaftStart = CGPoint(x: start.x - startDir.x * headLen * 0.72, y: start.y - startDir.y * headLen * 0.72)
            let shaftEnd = CGPoint(x: end.x - endDir.x * headLen * 0.72, y: end.y - endDir.y * headLen * 0.72)

            strokeShaft(start: shaftStart, end: shaftEnd, control: control, width: width, color: color, in: ctx)
            fillTriangleHead(tip: end, dir: endDir, length: headLen, halfWidth: headHalfW, color: color, in: ctx)
            fillTriangleHead(tip: start, dir: startDir, length: headLen, halfWidth: headHalfW, color: color, in: ctx)
        }

        ctx.restoreGState()
    }

    private static func unitDir(from p1: CGPoint, to p2: CGPoint) -> CGPoint {
        let dx = p2.x - p1.x
        let dy = p2.y - p1.y
        let l = max(0.001, hypot(dx, dy))
        return CGPoint(x: dx / l, y: dy / l)
    }

    private static func strokeShaft(start: CGPoint, end: CGPoint, control: CGPoint?, width: CGFloat, color: NSColor, in ctx: CGContext) {
        ctx.setStrokeColor(color.cgColor)
        ctx.setLineWidth(width)
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        ctx.beginPath()
        ctx.move(to: start)
        if let c = control {
            ctx.addQuadCurve(to: end, control: c)
        } else {
            ctx.addLine(to: end)
        }
        ctx.strokePath()
    }

    private static func fillTriangleHead(tip: CGPoint, dir: CGPoint, length: CGFloat, halfWidth: CGFloat, color: NSColor, in ctx: CGContext) {
        let perp = CGPoint(x: -dir.y, y: dir.x)
        let base = CGPoint(x: tip.x - dir.x * length, y: tip.y - dir.y * length)
        let p1 = CGPoint(x: base.x + perp.x * halfWidth, y: base.y + perp.y * halfWidth)
        let p2 = CGPoint(x: base.x - perp.x * halfWidth, y: base.y - perp.y * halfWidth)

        ctx.setFillColor(color.cgColor)
        ctx.beginPath()
        ctx.move(to: tip)
        ctx.addLine(to: p1)
        ctx.addLine(to: p2)
        ctx.closePath()
        ctx.fillPath()
    }

    // MARK: - Dimension Ruler Rendering (Strictly Vertical or Horizontal, Crisp Pill)
    private static func drawDimensionRuler(ann: CanvasAnnotation, vStart: CGPoint, vEnd: CGPoint, scale: CGFloat, auditUnit: Int, in ctx: CGContext) {
        let dx = abs(ann.endPoint.x - ann.startPoint.x)
        let dy = abs(ann.endPoint.y - ann.startPoint.y)
        let dist = Int(round(max(dx, dy)))
        let ink = ann.color
        let isOffGrid = (auditUnit > 1) && (dist > 0) && (dist <= 96) && (dist % auditUnit != 0)

        ctx.setStrokeColor(ink.cgColor)
        ctx.setLineWidth(max(1.4, 1.6 * min(1.5, scale)))
        ctx.strokeLineSegments(between: [vStart, vEnd])

        let tickLen: CGFloat = 6.5 * min(1.5, scale)
        let angle = atan2(vEnd.y - vStart.y, vEnd.x - vStart.x)
        let perp = angle + .pi / 2

        ctx.strokeLineSegments(between: [
            CGPoint(x: vStart.x + cos(perp) * tickLen, y: vStart.y + sin(perp) * tickLen),
            CGPoint(x: vStart.x - cos(perp) * tickLen, y: vStart.y - sin(perp) * tickLen),
            CGPoint(x: vEnd.x + cos(perp) * tickLen, y: vEnd.y + sin(perp) * tickLen),
            CGPoint(x: vEnd.x - cos(perp) * tickLen, y: vEnd.y - sin(perp) * tickLen)
        ])

        let mid = CGPoint(x: (vStart.x + vEnd.x) / 2, y: (vStart.y + vEnd.y) / 2)
        drawMeasurementPill(text: "\(dist)px", at: mid, fill: ink, showOffGridDot: isOffGrid)
    }

    public static func drawMeasurementPill(text: String, at center: CGPoint, fill: NSColor, showOffGridDot: Bool = false) {
        let str = text as NSString
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 10.5, weight: .bold),
            .foregroundColor: fill.relativeLuminance > 0.65 ? NSColor.black : NSColor.white
        ]
        let s = str.size(withAttributes: attrs)
        let extraDotW: CGFloat = showOffGridDot ? 8 : 0
        let w = s.width + 12 + extraDotW
        let h: CGFloat = 19
        let r = NSRect(x: center.x - w/2, y: center.y - h/2, width: w, height: h)

        fill.setFill()
        NSBezierPath(roundedRect: r, xRadius: 4.5, yRadius: 4.5).fill()
        str.draw(at: NSPoint(x: r.origin.x + 6, y: r.origin.y + 3), withAttributes: attrs)

        if showOffGridDot {
            let dotR = NSRect(x: r.maxX - 9, y: r.midY - 2.5, width: 5, height: 5)
            NSColor(red: 255/255, green: 159/255, blue: 10/255, alpha: 1.0).setFill()
            NSBezierPath(ovalIn: dotR).fill()
        }
    }

    // MARK: - Rectangle / Card Rendering (Stroke Default, Tinted, Solid Fill, Width, Corner Radius)
    private static func drawRectangle(ann: CanvasAnnotation, vStart: CGPoint, vEnd: CGPoint, scale: CGFloat, in ctx: CGContext) {
        let r = normalizedRect(from: vStart, to: vEnd)
        let cr = ann.cornerRadius * scale
        let strokeW = max(1.0, ann.strokeWidth * scale)
        let ink = ann.color
        let path = NSBezierPath(roundedRect: r, xRadius: cr, yRadius: cr)

        ctx.saveGState()
        switch ann.rectFillMode {
        case .stroke:
            ink.setStroke()
            path.lineWidth = strokeW
            path.stroke()

        case .tinted:
            ink.withAlphaComponent(0.18).setFill()
            path.fill()
            ink.setStroke()
            path.lineWidth = strokeW
            path.stroke()

        case .solid:
            ink.setFill()
            path.fill()
        }
        ctx.restoreGState()

        if ann.showSizeTag {
            let imgW = Int(round(abs(ann.endPoint.x - ann.startPoint.x)))
            let imgH = Int(round(abs(ann.endPoint.y - ann.startPoint.y)))
            let tagText = "\(imgW) × \(imgH) px" as NSString
            let attrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.monospacedDigitSystemFont(ofSize: 9.5, weight: .bold),
                .foregroundColor: NSColor.white
            ]
            let size = tagText.size(withAttributes: attrs)
            let tagRect = NSRect(x: r.minX, y: r.maxY + 4, width: size.width + 10, height: 16)
            NSColor.black.withAlphaComponent(0.86).setFill()
            NSBezierPath(roundedRect: tagRect, xRadius: 3.5, yRadius: 3.5).fill()
            tagText.draw(at: NSPoint(x: tagRect.origin.x + 5, y: tagRect.origin.y + 2), withAttributes: attrs)
        }
    }

    // MARK: - Text Callout Rendering (Plain Text | Pill Card | Speech Quote Bubble)
    private static func drawTextCallout(ann: CanvasAnnotation, mapper: Mapper, in ctx: CGContext) {
        let s = max(0.01, mapper.scale)
        let metrics = textMetrics(text: ann.text, fontSize: ann.strokeWidth, style: ann.textStyle, origin: ann.startPoint)
        let imgBox = metrics.bounds
        let vTopLeft = mapper.toCanvasPoint(imgBox.origin)
        let vBottomRight = mapper.toCanvasPoint(CGPoint(x: imgBox.maxX, y: imgBox.maxY))
        let r = normalizedRect(from: vTopLeft, to: vBottomRight)

        let displayText = ann.text.isEmpty ? "Text" : ann.text
        let textColor = ann.color
        let font = NSFont.systemFont(ofSize: metrics.fontSize, weight: ann.textStyle == .plain ? .semibold : .medium)
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = max(2, round(metrics.fontSize * 0.14))
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: textColor,
            .paragraphStyle: paragraph
        ]
        let attrStr = NSAttributedString(string: displayText, attributes: attrs)

        let padX = metrics.padX * s
        let padY = metrics.padY * s
        let textOrigin = CGPoint(x: r.origin.x + padX, y: r.origin.y + padY)
        let unscaledDrawRect = NSRect(
            x: 0,
            y: 0,
            width: max(12, metrics.textSize.width + 4),
            height: max(12, metrics.textSize.height + 4)
        )

        func drawScaledText() {
            ctx.saveGState()
            ctx.translateBy(x: textOrigin.x, y: textOrigin.y)
            ctx.scaleBy(x: s, y: s)
            attrStr.draw(in: unscaledDrawRect)
            ctx.restoreGState()
        }

        ctx.saveGState()
        switch ann.textStyle {
        case .plain:
            // High-legibility subtle contrast halo + drop shadow so plain text pops on dark/light UIs
            let isLightInk = textColor.relativeLuminance > 0.45
            ctx.setShadow(
                offset: CGSize(width: 0, height: -1),
                blur: 3.5,
                color: (isLightInk ? NSColor.black : NSColor.white).withAlphaComponent(isLightInk ? 0.65 : 0.72).cgColor
            )
            drawScaledText()

        case .card:
            let bg = textColor.relativeLuminance > 0.45
                ? NSColor(red: 22/255, green: 22/255, blue: 26/255, alpha: 0.92)
                : NSColor(red: 255/255, green: 255/255, blue: 255/255, alpha: 0.96)
            let border = textColor.relativeLuminance > 0.45
                ? NSColor.white.withAlphaComponent(0.18)
                : NSColor.black.withAlphaComponent(0.10)

            ctx.setShadow(offset: CGSize(width: 0, height: -3), blur: 10, color: NSColor.black.withAlphaComponent(0.18).cgColor)
            let cardPath = NSBezierPath(roundedRect: r, xRadius: 8 * s, yRadius: 8 * s)
            bg.setFill()
            cardPath.fill()
            ctx.setShadow(offset: .zero, blur: 0, color: nil)
            border.setStroke()
            cardPath.lineWidth = 0.8
            cardPath.stroke()

            drawScaledText()

        case .quoteBubble:
            let bg = textColor.relativeLuminance > 0.45
                ? NSColor(red: 22/255, green: 22/255, blue: 26/255, alpha: 0.94)
                : NSColor(red: 255/255, green: 255/255, blue: 255/255, alpha: 0.97)
            let border = textColor.relativeLuminance > 0.45
                ? NSColor.white.withAlphaComponent(0.18)
                : NSColor.black.withAlphaComponent(0.12)

            let bubblePath = speechBubblePath(rect: r, cornerRadius: 9 * s, tailWidth: 12 * s, tailHeight: 8.5 * s)
            ctx.setShadow(offset: CGSize(width: 0, height: -3), blur: 10, color: NSColor.black.withAlphaComponent(0.20).cgColor)
            bg.setFill()
            bubblePath.fill()
            ctx.setShadow(offset: .zero, blur: 0, color: nil)
            border.setStroke()
            bubblePath.lineWidth = 0.8
            bubblePath.stroke()

            drawScaledText()
        }
        ctx.restoreGState()
    }

    public static func speechBubblePath(rect r: NSRect, cornerRadius cr: CGFloat, tailWidth tw: CGFloat, tailHeight th: CGFloat) -> NSBezierPath {
        let radius = min(cr, min(r.width, r.height) / 2)
        let tailStartX = max(r.minX + radius + 2, min(r.maxX - radius - tw - 2, r.minX + radius + 8))
        let tailTipX = tailStartX - 2

        let p = NSBezierPath()
        // Bottom edge starting after tail
        p.move(to: NSPoint(x: tailStartX + tw, y: r.minY))
        p.line(to: NSPoint(x: r.maxX - radius, y: r.minY))
        p.appendArc(withCenter: NSPoint(x: r.maxX - radius, y: r.minY + radius), radius: radius, startAngle: 270, endAngle: 0, clockwise: false)
        p.line(to: NSPoint(x: r.maxX, y: r.maxY - radius))
        p.appendArc(withCenter: NSPoint(x: r.maxX - radius, y: r.maxY - radius), radius: radius, startAngle: 0, endAngle: 90, clockwise: false)
        p.line(to: NSPoint(x: r.minX + radius, y: r.maxY))
        p.appendArc(withCenter: NSPoint(x: r.minX + radius, y: r.maxY - radius), radius: radius, startAngle: 90, endAngle: 180, clockwise: false)
        p.line(to: NSPoint(x: r.minX, y: r.minY + radius))
        p.appendArc(withCenter: NSPoint(x: r.minX + radius, y: r.minY + radius), radius: radius, startAngle: 180, endAngle: 270, clockwise: false)
        p.line(to: NSPoint(x: tailStartX, y: r.minY))
        // Clean speech bubble pointer tail
        p.curve(to: NSPoint(x: tailTipX, y: r.minY - th),
                controlPoint1: NSPoint(x: tailStartX, y: r.minY - th * 0.45),
                controlPoint2: NSPoint(x: tailTipX + 2, y: r.minY - th))
        p.curve(to: NSPoint(x: tailStartX + tw, y: r.minY),
                controlPoint1: NSPoint(x: tailStartX + tw * 0.45, y: r.minY - th * 0.65),
                controlPoint2: NSPoint(x: tailStartX + tw * 0.8, y: r.minY))
        p.close()
        return p
    }

    // MARK: - Pin & Highlighter
    private static func drawNumberedPin(number: Int, center: CGPoint, diameter: CGFloat, color: NSColor, scale: CGFloat, in ctx: CGContext) {
        let r = NSRect(x: center.x - diameter/2, y: center.y - diameter/2, width: diameter, height: diameter)
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -2), blur: 5, color: NSColor.black.withAlphaComponent(0.25).cgColor)
        color.setFill()
        let circle = NSBezierPath(ovalIn: r)
        circle.fill()
        ctx.restoreGState()

        let strokeColor = color.relativeLuminance > 0.72 ? NSColor.black.withAlphaComponent(0.85) : NSColor.white
        strokeColor.setStroke()
        circle.lineWidth = max(1.4, 1.6 * min(1.4, scale))
        circle.stroke()

        let text = "\(number)" as NSString
        let fontSize = max(10, diameter * 0.50)
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: fontSize, weight: .bold),
            .foregroundColor: color.relativeLuminance > 0.72 ? NSColor.black : NSColor.white
        ]
        let s = text.size(withAttributes: attrs)
        text.draw(at: NSPoint(x: center.x - s.width / 2, y: center.y - s.height / 2), withAttributes: attrs)
    }

    private static func drawHighlighter(points: [CGPoint], width: CGFloat, color: NSColor) {
        guard !points.isEmpty else { return }
        let path = NSBezierPath()
        path.move(to: points[0])
        for pt in points.dropFirst() { path.line(to: pt) }
        path.lineWidth = width
        path.lineCapStyle = .round
        path.lineJoinStyle = .round
        color.withAlphaComponent(0.38).setStroke()
        path.stroke()
    }

    public static func normalizedRect(from p1: CGPoint, to p2: CGPoint) -> NSRect {
        NSRect(
            x: min(p1.x, p2.x),
            y: min(p1.y, p2.y),
            width: max(1, abs(p1.x - p2.x)),
            height: max(1, abs(p1.y - p2.y))
        )
    }

    /// Unified 6-dot floating drag grip capsule (shared between Canvas hover/selection and live inline Text editor).
    public static func drawDragGripPill(center: CGPoint, isHighlighted: Bool, in ctx: CGContext) {
        let w: CGFloat = 26
        let h: CGFloat = 15
        let pillRect = NSRect(x: center.x - w / 2, y: center.y - h / 2, width: w, height: h)
        let accent = NSColor(red: 10/255, green: 132/255, blue: 255/255, alpha: 1.0)

        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -1.5), blur: 5.0, color: NSColor.black.withAlphaComponent(0.22).cgColor)
        let path = NSBezierPath(roundedRect: pillRect, xRadius: h / 2, yRadius: h / 2)
        if isHighlighted {
            accent.setFill()
            path.fill()
            ctx.setShadow(offset: .zero, blur: 0, color: nil)
            NSColor.white.withAlphaComponent(0.35).setStroke()
            path.lineWidth = 0.8
            path.stroke()
        } else {
            NSColor.white.withAlphaComponent(0.96).setFill()
            path.fill()
            ctx.setShadow(offset: .zero, blur: 0, color: nil)
            accent.withAlphaComponent(0.85).setStroke()
            path.lineWidth = 1.0
            path.stroke()
        }

        let dotColor: NSColor = isHighlighted ? .white : accent
        dotColor.setFill()
        let dotR: CGFloat = 1.15
        let cols: [CGFloat] = [-4.5, 0, 4.5]
        let rows: [CGFloat] = [-2.2, 2.2]
        for dx in cols {
            for dy in rows {
                let dr = NSRect(x: center.x + dx - dotR, y: center.y + dy - dotR, width: dotR * 2, height: dotR * 2)
                NSBezierPath(ovalIn: dr).fill()
            }
        }
        ctx.restoreGState()
    }
}
