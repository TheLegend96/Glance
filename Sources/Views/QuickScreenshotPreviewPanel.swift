import SwiftUI
import AppKit
import Vision

@MainActor
public final class QuickScreenshotPreviewPanelController {
    public static let shared = QuickScreenshotPreviewPanelController()

    private var panel: NSPanel?
    private var globalKeyMonitor: Any?
    private var localKeyMonitor: Any?

    private var currentImage: NSImage?
    private var currentSourceRect: NSRect = .zero
    private var currentHasEmbeddedShadow: Bool = false
    private var currentScreen: NSScreen?

    private init() {}

    public func show(
        image: NSImage,
        sourceRect: NSRect,
        hasEmbeddedShadow: Bool = false,
        on screen: NSScreen? = nil
    ) {
        dismiss()

        self.currentImage = image
        self.currentSourceRect = sourceRect
        self.currentHasEmbeddedShadow = hasEmbeddedShadow
        self.currentScreen = screen ?? NSScreen.main ?? NSScreen.screens.first

        let panelSize = NSSize(width: 264, height: 228)
        let targetScreen = self.currentScreen ?? NSScreen.main ?? NSScreen()
        let visible = targetScreen.visibleFrame

        let origin = NSPoint(
            x: visible.maxX - panelSize.width - 28,
            y: visible.minY + 28
        )

        let p = NSPanel(
            contentRect: NSRect(origin: origin, size: panelSize),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        p.level = .screenSaver
        p.isFloatingPanel = true
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        p.isOpaque = false
        p.backgroundColor = .clear
        p.hasShadow = true
        p.hidesOnDeactivate = false

        let rootView = QuickScreenshotPreviewView(
            image: image,
            panel: p,
            onClose: { [weak self] in self?.dismiss() },
            onEdit: { [weak self] in self?.openInEditor() },
            onSave: { [weak self] in self?.saveToDownloads() }
        )

        p.contentView = NSHostingView(rootView: rootView)
        p.orderFrontRegardless()
        self.panel = p

        installPasteMonitors()
    }

    public func dismiss() {
        removePasteMonitors()
        panel?.orderOut(nil)
        panel = nil
    }

    // MARK: - Actions
    private func openInEditor() {
        guard let img = currentImage else { return }
        let rect = currentSourceRect
        let shadow = currentHasEmbeddedShadow
        let scr = currentScreen
        dismiss()
        ScreenshotEditorWindowController.shared.show(
            image: img,
            sourceRect: rect,
            hasEmbeddedShadow: shadow,
            on: scr
        )
    }

    private func saveToDownloads() {
        guard let img = currentImage,
              let tiff = img.tiffRepresentation,
              let rep = NSBitmapImageRep(data: tiff),
              let pngData = rep.representation(using: .png, properties: [:]) else { return }

        let downloads = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Downloads")

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd 'at' HH.mm.ss"
        let filename = "WindowSwitcher \(formatter.string(from: Date())).png"
        let destURL = downloads.appendingPathComponent(filename)

        do {
            try pngData.write(to: destURL, options: .atomic)
            ToastHUDController.shared.showSimpleToast(
                message: "Saved to Downloads",
                icon: "arrow.down.circle.fill",
                on: currentScreen
            )
            dismiss()
        } catch {
            ToastHUDController.shared.showSimpleToast(
                message: "Failed to save screenshot",
                icon: "exclamationmark.triangle",
                on: currentScreen
            )
        }
    }

    private func extractText() {
        guard let img = currentImage,
              let cgImage = img.cgImage(forProposedRect: nil, context: nil, hints: nil) else { return }

        let scr = currentScreen
        Task.detached(priority: .userInitiated) {
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            try? handler.perform([request])
            let text = (request.results ?? [])
                .compactMap { $0.topCandidates(1).first?.string }
                .joined(separator: "\n")

            await MainActor.run {
                if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    ToastHUDController.shared.showSimpleToast(
                        message: "No text detected",
                        icon: "text.viewfinder",
                        on: scr
                    )
                } else {
                    let pb = NSPasteboard.general
                    pb.clearContents()
                    pb.setString(text, forType: .string)
                    ToastHUDController.shared.showOCRToast(text: text, initialCut: false)
                }
            }
        }
    }

    // MARK: - Auto-dismiss on Command+V Paste
    private func installPasteMonitors() {
        removePasteMonitors()

        globalKeyMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if Self.isPasteOrEscape(event) {
                DispatchQueue.main.async {
                    self?.dismiss()
                }
            }
        }

        localKeyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if Self.isPasteOrEscape(event) {
                DispatchQueue.main.async {
                    self?.dismiss()
                }
                if event.keyCode == 53 { return nil }
            }
            return event
        }
    }

    private func removePasteMonitors() {
        if let g = globalKeyMonitor {
            NSEvent.removeMonitor(g)
            globalKeyMonitor = nil
        }
        if let l = localKeyMonitor {
            NSEvent.removeMonitor(l)
            localKeyMonitor = nil
        }
    }

    private nonisolated static func isPasteOrEscape(_ event: NSEvent) -> Bool {
        if event.keyCode == 53 { return true } // Esc
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        return flags == .command && event.keyCode == 9 // Cmd+V
    }
}

private final class QuickPreviewHoverState: ObservableObject {
    @Published var hoveredAction: String?
    @Published var isHoveringGrab: Bool = false
    @Published var isHoveringImage: Bool = false
    @Published var showCopiedBadge: Bool = true
}

// MARK: - Compact Floating Liquid Glass Preview UI
private struct QuickScreenshotPreviewView: View {
    let image: NSImage
    weak var panel: NSPanel?
    let onClose: () -> Void
    let onEdit: () -> Void
    let onSave: () -> Void

    @StateObject private var hoverState = QuickPreviewHoverState()

    var body: some View {
        let radius: CGFloat = 18

        VStack(spacing: 0) {
            // Top grab bar: Close (X) on left + centered 2x4 dot drag handle
            ZStack {
                PanelDragHandle(panel: panel) { hovering in
                    hoverState.isHoveringGrab = hovering
                }

                // Centered subtle grab dots
                VStack(spacing: 3) {
                    ForEach(0..<2, id: \.self) { _ in
                        HStack(spacing: 3.5) {
                            ForEach(0..<4, id: \.self) { _ in
                                Circle()
                                    .fill(Color.white.opacity(hoverState.isHoveringGrab ? 0.72 : 0.40))
                                    .frame(width: 2.5, height: 2.5)
                            }
                        }
                    }
                }
                .allowsHitTesting(false)

                HStack {
                    Button(action: onClose) {
                        Image(systemName: "xmark")
                            .font(.system(size: 10.5, weight: .semibold))
                            .foregroundColor(.white.opacity(0.78))
                            .frame(width: 22, height: 22)
                            .background(
                                Circle()
                                    .fill(hoverState.hoveredAction == "close" ? Color.white.opacity(0.18) : Color.white.opacity(0.06))
                            )
                    }
                    .buttonStyle(.plain)
                    .onHover { hoverState.hoveredAction = $0 ? "close" : nil }
                    .help("Close (Esc)")

                    Spacer()
                }
                .padding(.horizontal, 10)
            }
            .frame(height: 30)

            // Clickable & Draggable thumbnail preview -> click opens Edit, drag drops PNG into any app
            Button(action: onEdit) {
                ZStack(alignment: .topTrailing) {
                    Image(nsImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxWidth: 244, maxHeight: 138)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(Color.white.opacity(hoverState.isHoveringImage ? 0.28 : 0.12), lineWidth: 0.75)
                        )

                    if hoverState.showCopiedBadge {
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundColor(Color(red: 48/255, green: 209/255, blue: 88/255))
                            Text("Copied")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3.5)
                        .background(
                            Capsule(style: .continuous)
                                .fill(Color.black.opacity(0.68))
                        )
                        .overlay(
                            Capsule(style: .continuous)
                                .stroke(Color.white.opacity(0.16), lineWidth: 0.6)
                        )
                        .padding(6)
                        .transition(.opacity.combined(with: .scale(scale: 0.92)))
                    }
                }
            }
            .buttonStyle(.plain)
            .onDrag {
                if let tiff = image.tiffRepresentation,
                   let rep = NSBitmapImageRep(data: tiff),
                   let pngData = rep.representation(using: .png, properties: [:]) {
                    let tempURL = FileManager.default.temporaryDirectory
                        .appendingPathComponent("WindowSwitcher-\(Int(Date().timeIntervalSince1970)).png")
                    try? pngData.write(to: tempURL, options: .atomic)
                    return NSItemProvider(contentsOf: tempURL) ?? NSItemProvider(object: image)
                }
                return NSItemProvider(object: image)
            }
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
                    withAnimation(.easeOut(duration: 0.25)) {
                        hoverState.showCopiedBadge = false
                    }
                }
            }
            .onHover { hovering in
                hoverState.isHoveringImage = hovering
                if hovering {
                    NSCursor.pointingHand.push()
                } else {
                    NSCursor.pop()
                }
            }
            .help("Click to Edit in Designer Tools")
            .padding(.horizontal, 10)

            // Bottom action bar: prominent Edit pill + Save
            HStack(spacing: 8) {
                Button(action: onEdit) {
                    HStack(spacing: 5) {
                        Image(systemName: "pencil")
                            .font(.system(size: 12.5, weight: .semibold))
                        Text("Edit")
                            .font(.system(size: 12.5, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 30)
                    .background(
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .fill(Color(red: 10/255, green: 132/255, blue: 255/255).opacity(hoverState.hoveredAction == "edit" ? 0.95 : 0.82))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .stroke(Color.white.opacity(0.22), lineWidth: 0.6)
                    )
                }
                .buttonStyle(.plain)
                .onHover { hoverState.hoveredAction = $0 ? "edit" : nil }
                .help("Edit in Designer Tools")

                actionButton(id: "save", icon: "square.and.arrow.down", tooltip: "Save to Downloads", action: onSave)
            }
            .padding(.horizontal, 10)
            .padding(.top, 10)
            .padding(.bottom, 10)
        }
        .frame(width: 264, height: 228)
        .background(
            ZStack {
                ClearLiquidGlassBase(cornerRadius: radius)
                    .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))

                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Color(white: 0.08).opacity(0.42))

                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.16), Color.white.opacity(0.02), Color.clear],
                            startPoint: .top,
                            endPoint: .center
                        )
                    )
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        stops: [
                            .init(color: Color.white.opacity(0.44), location: 0.0),
                            .init(color: Color.white.opacity(0.16), location: 0.45),
                            .init(color: Color.white.opacity(0.08), location: 0.85),
                            .init(color: Color.white.opacity(0.16), location: 1.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 0.85
                )
        )
    }

    @ViewBuilder
    private func actionButton(id: String, icon: String, tooltip: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 13.5, weight: .medium))
                .foregroundColor(hoverState.hoveredAction == id ? .white : .white.opacity(0.84))
                .frame(width: 38, height: 30)
                .background(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(hoverState.hoveredAction == id ? Color.white.opacity(0.18) : Color.white.opacity(0.08))
                )
        }
        .buttonStyle(.plain)
        .onHover { hoverState.hoveredAction = $0 ? id : nil }
        .help(tooltip)
    }
}

// MARK: - Native AppKit Drag Handle with Open/Closed Hand Cursor
private struct PanelDragHandle: NSViewRepresentable {
    weak var panel: NSPanel?
    let onHover: (Bool) -> Void

    func makeNSView(context: Context) -> DragHandleNSView {
        let view = DragHandleNSView()
        view.panel = panel
        view.onHover = onHover
        return view
    }

    func updateNSView(_ nsView: DragHandleNSView, context: Context) {
        nsView.panel = panel
        nsView.onHover = onHover
    }
}

private final class DragHandleNSView: NSView {
    weak var panel: NSPanel?
    var onHover: ((Bool) -> Void)?
    private var trackingArea: NSTrackingArea?
    private var initialMouseLocation: NSPoint = .zero
    private var initialWindowOrigin: NSPoint = .zero

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let ta = trackingArea {
            removeTrackingArea(ta)
        }
        let ta = NSTrackingArea(
            rect: bounds,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self,
            userInfo: nil
        )
        addTrackingArea(ta)
        trackingArea = ta
    }

    override func resetCursorRects() {
        addCursorRect(bounds, cursor: .openHand)
    }

    override func mouseEntered(with event: NSEvent) {
        NSCursor.openHand.push()
        onHover?(true)
    }

    override func mouseExited(with event: NSEvent) {
        NSCursor.pop()
        onHover?(false)
    }

    override func mouseDown(with event: NSEvent) {
        guard let win = panel ?? self.window else { return }
        NSCursor.closedHand.push()
        initialMouseLocation = NSEvent.mouseLocation
        initialWindowOrigin = win.frame.origin
    }

    override func mouseDragged(with event: NSEvent) {
        guard let win = panel ?? self.window else { return }
        let current = NSEvent.mouseLocation
        let dx = current.x - initialMouseLocation.x
        let dy = current.y - initialMouseLocation.y
        win.setFrameOrigin(NSPoint(x: initialWindowOrigin.x + dx, y: initialWindowOrigin.y + dy))
    }

    override func mouseUp(with event: NSEvent) {
        NSCursor.pop()
    }
}
