import AppKit
import SwiftUI
import ScreenCaptureKit

@MainActor
public final class ScrollingCaptureManager {
    public static let shared = ScrollingCaptureManager()

    private var selectionPanel: NSPanel?
    private var hudPanel: NSPanel?
    private var isCapturing = false
    private var shouldStop = false
    private var localEscMonitor: Any?
    private var globalEscMonitor: Any?
    private let hudState = ScrollingHUDState()

    private init() {}

    public func start() {
        guard !isCapturing else { return }
        let mouseLoc = NSEvent.mouseLocation
        let screen = NSScreen.screens.first(where: { NSMouseInRect(mouseLoc, $0.frame, false) })
            ?? NSScreen.main
            ?? NSScreen.screens.first
        guard let targetScreen = screen else { return }

        let panel = NSPanel(
            contentRect: targetScreen.frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.level = .screenSaver
        panel.isFloatingPanel = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false

        let view = ScrollingSelectionView(frame: NSRect(origin: .zero, size: targetScreen.frame.size))
        view.onSelected = { [weak self] localRect in
            let globalRect = NSRect(
                x: targetScreen.frame.origin.x + localRect.origin.x,
                y: targetScreen.frame.origin.y + localRect.origin.y,
                width: localRect.width,
                height: localRect.height
            )
            self?.selectionPanel?.orderOut(nil)
            self?.selectionPanel = nil
            self?.beginAutoScroll(rect: globalRect, on: targetScreen)
        }
        view.onCancel = { [weak self] in
            self?.cleanup()
        }

        panel.contentView = view
        panel.makeKeyAndOrderFront(nil)
        panel.makeFirstResponder(view)
        self.selectionPanel = panel
        installEscMonitors()
    }

    public func stopEarly() {
        shouldStop = true
    }

    private func cleanup() {
        removeEscMonitors()
        selectionPanel?.orderOut(nil)
        selectionPanel = nil
        hudPanel?.orderOut(nil)
        hudPanel = nil
        isCapturing = false
        shouldStop = false
    }

    private func showProgressHUD(on screen: NSScreen) {
        let size = NSSize(width: 240, height: 44)
        let origin = NSPoint(
            x: screen.visibleFrame.midX - size.width * 0.5,
            y: screen.visibleFrame.minY + 36
        )
        let p = NSPanel(
            contentRect: NSRect(origin: origin, size: size),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        p.level = .screenSaver
        p.isFloatingPanel = true
        p.isOpaque = false
        p.backgroundColor = .clear
        p.hasShadow = true

        let hudView = ScrollingProgressHUDView(state: hudState) {
            ScrollingCaptureManager.shared.stopEarly()
        }

        p.contentView = NSHostingView(rootView: hudView)
        p.orderFrontRegardless()
        self.hudPanel = p
    }

    private func beginAutoScroll(rect: NSRect, on screen: NSScreen) {
        guard rect.width >= 40 && rect.height >= 40 else {
            cleanup()
            return
        }
        isCapturing = true
        shouldStop = false
        hudState.frameCount = 0
        showProgressHUD(on: screen)

        let scale = screen.backingScaleFactor
        // Convert Cocoa bottom-left rect to Quartz top-left rect
        let primaryH = NSScreen.screens.first?.frame.height ?? screen.frame.height
        let quartzRect = CGRect(
            x: rect.origin.x,
            y: primaryH - rect.origin.y - rect.height,
            width: rect.width,
            height: rect.height
        )
        let scrollPoint = CGPoint(x: quartzRect.midX, y: quartzRect.midY)

        Task {
            var captured: [(image: CGImage, overlapWithPrev: Int)] = []
            let maxFrames = 24

            // Move cursor into the selected scrollable region so scroll events target it reliably
            CGWarpMouseCursorPosition(scrollPoint)
            try? await Task.sleep(nanoseconds: 120_000_000)

            for step in 0..<maxFrames {
                if shouldStop { break }

                if let img = await captureRegion(quartzRect: quartzRect, screen: screen, scale: scale) {
                    if let prev = captured.last?.image {
                        if Self.imagesAreNearlyIdentical(prev, img) {
                            break // Reached bottom of scroll area
                        }
                        let overlap = Self.findVerticalOverlap(top: prev, bottom: img)
                        if overlap >= Int(Double(img.height) * 0.94) {
                            break // Page barely moved
                        }
                        captured.append((img, overlap))
                    } else {
                        captured.append((img, 0))
                    }
                    await MainActor.run {
                        self.hudState.frameCount = captured.count
                    }
                }

                if step < maxFrames - 1 && !shouldStop {
                    if let ev = CGEvent(
                        scrollWheelEvent2Source: nil,
                        units: .pixel,
                        wheelCount: 1,
                        wheel1: -Int32(rect.height * 0.40),
                        wheel2: 0,
                        wheel3: 0
                    ) {
                        ev.location = scrollPoint
                        ev.post(tap: .cghidEventTap)
                    }
                    try? await Task.sleep(nanoseconds: 450_000_000)
                }
            }

            let stitched = Self.stitchVertically(segments: captured)
            await MainActor.run {
                self.cleanup()
                guard let finalCG = stitched else {
                    ToastHUDController.shared.showSimpleToast(message: "Scrolling capture failed", icon: "xmark.circle", on: screen)
                    return
                }
                let nsImage = NSImage(cgImage: finalCG, size: NSSize(width: CGFloat(finalCG.width) / scale, height: CGFloat(finalCG.height) / scale))
                let pb = NSPasteboard.general
                pb.clearContents()
                pb.writeObjects([nsImage])
                RecentCapturesManager.shared.record(image: nsImage, title: "Scrolling Capture")
                QuickScreenshotPreviewPanelController.shared.show(
                    image: nsImage,
                    sourceRect: rect,
                    hasEmbeddedShadow: false,
                    on: screen
                )
            }
        }
    }

    private func captureRegion(quartzRect: CGRect, screen: NSScreen, scale: CGFloat) async -> CGImage? {
        guard let content = try? await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true) else {
            return nil
        }
        let displayID = (screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value ?? CGMainDisplayID()
        guard let scDisplay = content.displays.first(where: { $0.displayID == displayID }) ?? content.displays.first else {
            return nil
        }
        let excluded = content.windows.filter { $0.owningApplication?.bundleIdentifier == Bundle.main.bundleIdentifier }
        let filter = SCContentFilter(display: scDisplay, excludingWindows: excluded)
        let cfg = SCStreamConfiguration()
        cfg.sourceRect = CGRect(
            x: quartzRect.origin.x - screen.frame.origin.x,
            y: quartzRect.origin.y,
            width: quartzRect.width,
            height: quartzRect.height
        )
        cfg.width = max(2, Int(quartzRect.width * scale))
        cfg.height = max(2, Int(quartzRect.height * scale))
        cfg.scalesToFit = false
        cfg.capturesAudio = false
        cfg.showsCursor = false
        return try? await SCScreenshotManager.captureImage(contentFilter: filter, configuration: cfg)
    }

    private static func imagesAreNearlyIdentical(_ a: CGImage, _ b: CGImage) -> Bool {
        guard a.width == b.width, a.height == b.height,
              let da = a.dataProvider?.data as Data?,
              let db = b.dataProvider?.data as Data? else { return false }
        if da == db { return true }
        let step = max(16, (a.width * a.height) / 1500)
        var totalDiff = 0
        var samples = 0
        let bpr = a.bytesPerRow
        for y in stride(from: 0, to: a.height, by: max(2, a.height / 40)) {
            let row = y * bpr
            for x in stride(from: 0, to: a.width, by: max(2, step / 20)) {
                let idx = row + x * 4
                if idx + 2 < da.count && idx + 2 < db.count {
                    totalDiff += abs(Int(da[idx]) - Int(db[idx]))
                    totalDiff += abs(Int(da[idx + 1]) - Int(db[idx + 1]))
                    totalDiff += abs(Int(da[idx + 2]) - Int(db[idx + 2]))
                    samples += 3
                }
            }
        }
        guard samples > 0 else { return false }
        return Double(totalDiff) / Double(samples) < 2.0
    }

    public static func stitchVertically(segments: [(image: CGImage, overlapWithPrev: Int)]) -> CGImage? {
        guard let first = segments.first?.image else { return nil }
        if segments.count == 1 { return first }

        let w = first.width
        var totalHeight = first.height
        var drawPlans: [(crop: CGImage, yFromTop: Int)] = [(first, 0)]

        for i in 1..<segments.count {
            let img = segments[i].image
            let overlap = max(0, min(img.height - 1, segments[i].overlapWithPrev))
            let newH = img.height - overlap
            guard newH > 0 else { continue }
            // Crop only the newly revealed bottom portion (y in CGImage top-down pixel coordinates)
            if let cropped = img.cropping(to: CGRect(x: 0, y: overlap, width: img.width, height: newH)) {
                drawPlans.append((cropped, totalHeight))
                totalHeight += newH
            }
        }

        let cs = CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(
            data: nil,
            width: w,
            height: totalHeight,
            bitsPerComponent: 8,
            bytesPerRow: w * 4,
            space: cs,
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        ) else { return first }

        for plan in drawPlans {
            let cgY = totalHeight - plan.yFromTop - plan.crop.height
            ctx.draw(plan.crop, in: CGRect(x: 0, y: cgY, width: w, height: plan.crop.height))
        }
        return ctx.makeImage()
    }

    public static func findVerticalOverlap(top: CGImage, bottom: CGImage) -> Int {
        let h = min(top.height, bottom.height)
        let w = min(top.width, bottom.width)
        guard h > 30, w > 30,
              let topData = top.dataProvider?.data as Data?,
              let botData = bottom.dataProvider?.data as Data? else { return 0 }

        let bprTop = top.bytesPerRow
        let bprBot = bottom.bytesPerRow
        // Ignore outermost 4% horizontal edges (scrollbars)
        let xStart = max(0, Int(Double(w) * 0.04))
        let xEnd = min(w, Int(Double(w) * 0.96))
        let sampleXStep = max(4, (xEnd - xStart) / 36)
        let minSearch = max(24, Int(Double(h) * 0.12))
        let maxSearch = min(h - 10, Int(Double(h) * 0.90))
        guard maxSearch >= minSearch else { return 0 }

        var bestOverlap = 0
        var bestMeanDiff = Double.greatestFiniteMagnitude

        // Step downward from largest overlap to smallest using a NEGATIVE stride
        for overlap in stride(from: maxSearch, through: minSearch, by: -2) {
            var diff = 0
            var samples = 0
            let rowsToCheck = min(44, overlap)
            let rowStep = max(1, overlap / rowsToCheck)

            for r in stride(from: 0, to: overlap, by: rowStep) {
                let yTop = top.height - overlap + r
                let yBot = r
                let rowTop = yTop * bprTop
                let rowBot = yBot * bprBot
                for x in stride(from: xStart, to: xEnd, by: sampleXStep) {
                    let iTop = rowTop + x * 4
                    let iBot = rowBot + x * 4
                    if iTop + 2 < topData.count && iBot + 2 < botData.count {
                        diff += abs(Int(topData[iTop]) - Int(botData[iBot]))
                        diff += abs(Int(topData[iTop + 1]) - Int(botData[iBot + 1]))
                        diff += abs(Int(topData[iTop + 2]) - Int(botData[iBot + 2]))
                        samples += 3
                    }
                }
            }
            guard samples > 0 else { continue }
            let meanDiff = Double(diff) / Double(samples)
            if meanDiff < bestMeanDiff {
                bestMeanDiff = meanDiff
                bestOverlap = overlap
            }
        }
        // Only accept overlap if pixels actually match closely; otherwise treat as non-overlapping
        return bestMeanDiff < 18.0 ? bestOverlap : 0
    }

    private func installEscMonitors() {
        removeEscMonitors()
        localEscMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] ev in
            if ev.keyCode == 53 {
                DispatchQueue.main.async { self?.stopEarly(); self?.cleanup() }
                return nil
            }
            return ev
        }
        globalEscMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] ev in
            if ev.keyCode == 53 {
                DispatchQueue.main.async { self?.stopEarly(); self?.cleanup() }
            }
        }
    }

    private func removeEscMonitors() {
        if let l = localEscMonitor { NSEvent.removeMonitor(l); localEscMonitor = nil }
        if let g = globalEscMonitor { NSEvent.removeMonitor(g); globalEscMonitor = nil }
    }
}

private final class ScrollingHUDState: ObservableObject {
    @Published var frameCount: Int = 0
}

private struct ScrollingProgressHUDView: View {
    @ObservedObject var state: ScrollingHUDState
    let onDone: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            ProgressView()
                .scaleEffect(0.65)
                .frame(width: 16, height: 16)
            Text(state.frameCount > 0 ? "Scrolling · \(state.frameCount)" : "Scrolling...")
                .font(.system(size: 12.5, weight: .medium))
                .foregroundColor(.white)
            Spacer()
            Button("Done", action: onDone)
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
        }
        .padding(.horizontal, 14)
        .frame(width: 240, height: 44)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(white: 0.12).opacity(0.90))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color.white.opacity(0.16), lineWidth: 0.8)
        )
    }
}

private final class ScrollingSelectionView: NSView {
    var onSelected: ((NSRect) -> Void)?
    var onCancel: (() -> Void)?
    private var startPoint: NSPoint?
    private var currentPoint: NSPoint?

    override var acceptsFirstResponder: Bool { true }

    override func resetCursorRects() {
        addCursorRect(bounds, cursor: .crosshair)
    }

    override func keyDown(with event: NSEvent) {
        if event.keyCode == 53 { onCancel?() }
    }

    override func mouseDown(with event: NSEvent) {
        startPoint = convert(event.locationInWindow, from: nil)
        currentPoint = startPoint
        needsDisplay = true
    }

    override func mouseDragged(with event: NSEvent) {
        currentPoint = convert(event.locationInWindow, from: nil)
        needsDisplay = true
    }

    override func mouseUp(with event: NSEvent) {
        guard let s = startPoint, let c = currentPoint else { return }
        let rect = NSRect(
            x: min(s.x, c.x),
            y: min(s.y, c.y),
            width: abs(c.x - s.x),
            height: abs(c.y - s.y)
        )
        if rect.width >= 40 && rect.height >= 40 {
            onSelected?(rect)
        } else {
            onCancel?()
        }
    }

    override func draw(_ dirtyRect: NSRect) {
        NSColor.black.withAlphaComponent(0.28).setFill()
        bounds.fill()

        if let s = startPoint, let c = currentPoint {
            let rect = NSRect(x: min(s.x, c.x), y: min(s.y, c.y), width: abs(c.x - s.x), height: abs(c.y - s.y))
            NSColor.clear.setFill()
            rect.fill(using: .copy)
            NSColor(calibratedRed: 10/255, green: 132/255, blue: 255/255, alpha: 1).setStroke()
            let path = NSBezierPath(rect: rect)
            path.lineWidth = 2.0
            path.stroke()
        }
    }
}
