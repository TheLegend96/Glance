import SwiftUI
import AppKit

@MainActor
public final class RecentCapturesWindowController {
    public static let shared = RecentCapturesWindowController()
    private var window: NSWindow?

    private init() {}

    public func show() {
        RecentCapturesManager.shared.pruneExpired()
        NSApp.setActivationPolicy(.regular)

        if window == nil {
            let win = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 880, height: 600),
                styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                backing: .buffered,
                defer: false
            )
            win.minSize = NSSize(width: 640, height: 440)
            win.center()
            win.title = "Recent Captures"
            win.titlebarAppearsTransparent = true
            win.titleVisibility = .hidden
            win.isReleasedWhenClosed = false
            win.contentView = NSHostingView(rootView: RecentCapturesView())
            self.window = win
        }

        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}

private final class RecentCapturesUIState: ObservableObject {
    @Published var selectedKind: RecentCaptureKind = .screenshot
    @Published var columnWidth: Double = 240
    @Published var hoveredID: UUID?
}

private struct RecentCapturesView: View {
    @ObservedObject private var manager = RecentCapturesManager.shared
    @StateObject private var uiState = RecentCapturesUIState()

    private var filteredItems: [RecentCaptureItem] {
        manager.items.filter { $0.kind == uiState.selectedKind }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Minimalist top bar
            HStack(spacing: 16) {
                Spacer().frame(width: 64)

                // Segmented tabs
                HStack(spacing: 6) {
                    tabButton(
                        title: "Screenshots",
                        count: manager.items.filter { $0.kind == .screenshot }.count,
                        icon: "photo.on.rectangle",
                        kind: .screenshot
                    )
                    tabButton(
                        title: "Text Captures",
                        count: manager.items.filter { $0.kind == .text }.count,
                        icon: "text.viewfinder",
                        kind: .text
                    )
                }

                Spacer()

                // Tile size slider
                HStack(spacing: 6) {
                    Image(systemName: "square.grid.3x3")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                    Slider(value: $uiState.columnWidth, in: 160...340)
                        .frame(width: 90)
                        .controlSize(.mini)
                }

                if !filteredItems.isEmpty {
                    Button("Clear") {
                        manager.clear(kind: uiState.selectedKind)
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.primary.opacity(0.06))
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)

            Divider().opacity(0.5)

            // Content
            if filteredItems.isEmpty {
                emptyState
            } else {
                GeometryReader { geo in
                    let spacing: CGFloat = 14
                    let usableW = max(200, geo.size.width - 36)
                    let colCount = max(1, Int((usableW + spacing) / (CGFloat(uiState.columnWidth) + spacing)))
                    let columns = distributeIntoColumns(filteredItems, columnCount: colCount)

                    ScrollView {
                        HStack(alignment: .top, spacing: spacing) {
                            ForEach(0..<colCount, id: \.self) { colIdx in
                                LazyVStack(spacing: spacing) {
                                    ForEach(columns[colIdx]) { item in
                                        masonryTile(item)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                        .padding(18)
                    }
                }
            }
        }
        .frame(minWidth: 640, minHeight: 440)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private func distributeIntoColumns(_ items: [RecentCaptureItem], columnCount: Int) -> [[RecentCaptureItem]] {
        var cols = Array(repeating: [RecentCaptureItem](), count: columnCount)
        for (idx, item) in items.enumerated() {
            cols[idx % columnCount].append(item)
        }
        return cols
    }

    @ViewBuilder
    private func tabButton(title: String, count: Int, icon: String, kind: RecentCaptureKind) -> some View {
        let active = uiState.selectedKind == kind
        Button {
            uiState.selectedKind = kind
        } label: {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 11.5, weight: .medium))
                Text(title)
                    .font(.system(size: 12.5, weight: active ? .semibold : .medium))
                if count > 0 {
                    Text("\(count)")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(active ? .primary : .secondary)
                }
            }
            .foregroundColor(active ? .primary : .secondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(active ? Color.primary.opacity(0.08) : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Spacer()
            Image(systemName: uiState.selectedKind == .screenshot ? "photo.on.rectangle.angled" : "text.viewfinder")
                .font(.system(size: 32, weight: .light))
                .foregroundColor(.secondary.opacity(0.5))
            Text(uiState.selectedKind == .screenshot ? "No recent screenshots" : "No recent text captures")
                .font(.system(size: 14, weight: .semibold))
            Text("Captures are kept for 24 hours and auto-deleted.")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder
    private func masonryTile(_ item: RecentCaptureItem) -> some View {
        let isHovered = uiState.hoveredID == item.id

        ZStack(alignment: .bottomTrailing) {
            if item.kind == .screenshot, let img = manager.image(for: item) {
                Image(nsImage: img)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(Color.primary.opacity(isHovered ? 0.22 : 0.08), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(isHovered ? 0.14 : 0.06), radius: isHovered ? 10 : 4, y: 2)
                    .onTapGesture { openInEditor(item) }
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    Text(item.textContent ?? "")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(.primary)
                        .lineLimit(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(relativeTime(item.timestamp))
                        .font(.system(size: 10.5))
                        .foregroundColor(.secondary)
                }
                .padding(12)
                .background(Color(nsColor: .controlBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Color.primary.opacity(isHovered ? 0.22 : 0.08), lineWidth: 1)
                )
                .onTapGesture { copyItem(item) }
            }

            if isHovered {
                HStack(spacing: 4) {
                    if item.kind == .screenshot {
                        hoverPill(icon: "pencil", tooltip: "Edit") { openInEditor(item) }
                    }
                    hoverPill(icon: "doc.on.doc", tooltip: "Copy") { copyItem(item) }
                    hoverPill(icon: "trash", tooltip: "Delete") { manager.remove(item) }
                }
                .padding(6)
                .transition(.opacity)
            }
        }
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.12)) {
                uiState.hoveredID = hovering ? item.id : nil
            }
        }
    }

    @ViewBuilder
    private func hoverPill(icon: String, tooltip: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 24, height: 24)
                .background(Color.black.opacity(0.72))
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
        .help(tooltip)
    }

    private func openInEditor(_ item: RecentCaptureItem) {
        guard let img = manager.image(for: item) else { return }
        ScreenshotEditorWindowController.shared.show(
            image: img,
            sourceRect: NSRect(origin: .zero, size: img.size)
        )
    }

    private func copyItem(_ item: RecentCaptureItem) {
        let pb = NSPasteboard.general
        pb.clearContents()
        if item.kind == .screenshot, let img = manager.image(for: item) {
            pb.writeObjects([img])
            ToastHUDController.shared.showSimpleToast(message: "Copied screenshot", icon: "doc.on.doc.fill")
        } else if let txt = item.textContent {
            pb.setString(txt, forType: .string)
            ToastHUDController.shared.showSimpleToast(message: "Copied text", icon: "doc.on.doc.fill")
        }
    }

    private func relativeTime(_ date: Date) -> String {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .abbreviated
        return f.localizedString(for: date, relativeTo: Date())
    }
}
