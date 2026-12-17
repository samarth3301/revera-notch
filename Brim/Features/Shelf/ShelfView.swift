import SwiftUI

struct ShelfView: View {
    @Environment(ShelfStore.self) private var shelf
    var isDropTargeted = false

    var body: some View {
        Group {
            if shelf.items.isEmpty {
                EmptyState(symbol: "tray.and.arrow.down", message: "Drop files here to keep them at hand")
            } else {
                HStack(spacing: 12) {
                    ScrollView(.horizontal) {
                        HStack(spacing: 6) {
                            ForEach(shelf.items) { ShelfItemView(item: $0) }
                        }
                        .frame(maxHeight: .infinity)
                    }
                    .scrollIndicators(.never)
                    VStack(spacing: 8) {
                        Button { shelf.airDrop(shelf.items.map(\.url)) } label: {
                            Label("AirDrop", systemImage: "dot.radiowaves.left.and.right")
                        }
                        Button { shelf.clear() } label: { Label("Clear", systemImage: "xmark") }
                    }
                    .buttonStyle(PillButtonStyle())
                    .fixedSize()
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.white.opacity(isDropTargeted ? 0.7 : 0), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                .padding(-6)
        }
    }
}

private struct ShelfItemView: View {
    @Environment(ShelfStore.self) private var shelf
    let item: ShelfItem
    @State private var isHovering = false

    var body: some View {
        VStack(spacing: 6) {
            if let thumbnail = item.thumbnail {
                Image(nsImage: thumbnail).resizable().scaledToFit().frame(width: 56, height: 56)
            }
            Text(item.url.lastPathComponent)
                .font(.system(size: 11))
                .foregroundStyle(Color.notchPrimary)
                .lineLimit(1)
                .truncationMode(.middle)
        }
        .frame(width: 80)
        .padding(6)
        .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.white.opacity(isHovering ? 0.1 : 0)))
        .overlay(alignment: .topTrailing) {
            if isHovering {
                Button { shelf.remove(item) } label: {
                    Image(systemName: "xmark.circle.fill")
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.black, .white)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Remove \(item.url.lastPathComponent)")
            }
        }
        .onHover { isHovering = $0 }
        .onTapGesture(count: 2) { NSWorkspace.shared.open(item.url) }
        .onDrag {
            NSItemProvider(contentsOf: item.url) ?? NSItemProvider()
        }
        .contextMenu {
            Button("Open") { NSWorkspace.shared.open(item.url) }
            Button("Show in Finder") { NSWorkspace.shared.activateFileViewerSelecting([item.url]) }
            Button("AirDrop") { shelf.airDrop([item.url]) }
            Divider()
            Button("Remove from shelf") { shelf.remove(item) }
        }
        .help(item.url.path)
    }
}
