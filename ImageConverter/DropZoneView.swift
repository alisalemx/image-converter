import SwiftUI
import UniformTypeIdentifiers

struct DropZoneView: View {
    @Binding var droppedFiles: [URL]
    @State private var isHovering = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(
                    style: StrokeStyle(lineWidth: 2, dash: [8])
                )
                .foregroundColor(isHovering ? .accentColor : .secondary)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isHovering ? Color.accentColor.opacity(0.1) : Color.clear)
                )

            VStack(spacing: 12) {
                Image(systemName: "photo.on.rectangle.angled")
                    .font(.system(size: 48))
                    .foregroundColor(isHovering ? .accentColor : .secondary)

                Text("Drop HEIC/HEIF files here")
                    .font(.headline)
                    .foregroundColor(.primary)

                Text("or click to select files")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .frame(minHeight: 200)
        .onDrop(of: [.fileURL], isTargeted: $isHovering) { providers in
            handleDrop(providers: providers)
            return true
        }
        .onTapGesture {
            selectFiles()
        }
    }

    private func handleDrop(providers: [NSItemProvider]) {
        var urls: [URL] = []

        let group = DispatchGroup()

        for provider in providers {
            group.enter()
            provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
                defer { group.leave() }

                if let data = item as? Data,
                   let url = URL(dataRepresentation: data, relativeTo: nil),
                   ImageConverter.isHEICFile(url) {
                    urls.append(url)
                } else if let urlData = item as? URL,
                          ImageConverter.isHEICFile(urlData) {
                    urls.append(urlData)
                }
            }
        }

        group.notify(queue: .main) {
            droppedFiles = urls
        }
    }

    private func selectFiles() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = [
            UTType(filenameExtension: "heic") ?? .image,
            UTType(filenameExtension: "heif") ?? .image
        ]

        if panel.runModal() == .OK {
            droppedFiles = panel.urls.filter { ImageConverter.isHEICFile($0) }
        }
    }
}
