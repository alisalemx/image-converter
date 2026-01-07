import SwiftUI

struct ContentView: View {
    @State private var droppedFiles: [URL] = []
    @State private var outputFolder: URL?
    @State private var selectedFormat: OutputFormat = .jpeg
    @State private var quality: Double = 1.0
    @State private var savedJpegQuality: Double = 1.0
    @State private var isConverting = false
    @State private var results: [ConversionResult] = []
    @State private var showResults = false

    var body: some View {
        VStack(spacing: 20) {
            DropZoneView(droppedFiles: $droppedFiles)

            if !droppedFiles.isEmpty {
                fileListSection
            }

            outputFolderSection

            settingsSection

            convertButton

            if showResults {
                resultsSection
            }
        }
        .padding(24)
        .frame(minWidth: 450, minHeight: 500)
    }

    private var fileListSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("\(droppedFiles.count) file(s) selected")
                    .font(.headline)

                Spacer()

                Button("Clear") {
                    droppedFiles.removeAll()
                    results.removeAll()
                    showResults = false
                }
                .buttonStyle(.plain)
                .foregroundColor(.accentColor)
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(droppedFiles, id: \.self) { url in
                        HStack {
                            Image(systemName: "photo")
                                .foregroundColor(.secondary)
                            Text(url.lastPathComponent)
                                .lineLimit(1)
                                .truncationMode(.middle)
                            Spacer()
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
            .frame(maxHeight: 100)
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(8)
    }

    private var outputFolderSection: some View {
        HStack {
            Text("Save to")
                .frame(width: 100, alignment: .leading)

            if let folder = outputFolder {
                Text(folder.lastPathComponent)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .foregroundColor(.primary)
            } else {
                Text("Select folder...")
                    .foregroundColor(.secondary)
            }

            Spacer()

            Button("Choose...") {
                selectOutputFolder()
            }
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(8)
    }

    private func selectOutputFolder() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.message = "Select folder to save converted images"
        panel.prompt = "Select"

        if panel.runModal() == .OK {
            outputFolder = panel.url
        }
    }

    private var settingsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Output Format")
                    .frame(width: 100, alignment: .leading)

                Picker("", selection: $selectedFormat) {
                    ForEach(OutputFormat.allCases) { format in
                        Text(format.rawValue).tag(format)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 150)

                Spacer()
            }

            HStack {
                Text("Quality")
                    .frame(width: 100, alignment: .leading)

                Slider(value: $quality, in: 0.1...1.0, step: 0.1)
                    .disabled(!selectedFormat.supportsQuality)

                Text("\(Int(quality * 100))%")
                    .frame(width: 45, alignment: .trailing)
                    .foregroundColor(selectedFormat.supportsQuality ? .primary : .secondary)
            }
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(8)
        .onChange(of: selectedFormat) { newFormat in
            if newFormat.supportsQuality {
                quality = savedJpegQuality
            } else {
                savedJpegQuality = quality
                quality = 1.0
            }
        }
        .onChange(of: quality) { newQuality in
            if selectedFormat.supportsQuality {
                savedJpegQuality = newQuality
            }
        }
    }

    private var convertButton: some View {
        Button(action: convertFiles) {
            HStack {
                if isConverting {
                    ProgressView()
                        .scaleEffect(0.7)
                        .frame(width: 16, height: 16)
                }
                Text(isConverting ? "Converting..." : "Convert")
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
        .buttonStyle(.borderedProminent)
        .disabled(droppedFiles.isEmpty || outputFolder == nil || isConverting)
    }

    private var resultsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            let successCount = results.filter(\.success).count
            let failCount = results.count - successCount

            HStack {
                Image(systemName: successCount == results.count ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                    .foregroundColor(successCount == results.count ? .green : .orange)

                Text("\(successCount) converted successfully")
                    .foregroundColor(.green)

                if failCount > 0 {
                    Text(", \(failCount) failed")
                        .foregroundColor(.red)
                }

                Spacer()
            }
            .font(.headline)

            if results.contains(where: { !$0.success }) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(results.filter { !$0.success }) { result in
                            HStack {
                                Image(systemName: "xmark.circle")
                                    .foregroundColor(.red)
                                Text(result.sourceURL.lastPathComponent)
                                    .lineLimit(1)
                                if let error = result.errorMessage {
                                    Text("- \(error)")
                                        .foregroundColor(.secondary)
                                        .lineLimit(1)
                                }
                            }
                            .font(.caption)
                        }
                    }
                }
                .frame(maxHeight: 80)
            }
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(8)
    }

    private func convertFiles() {
        guard let outputFolder = outputFolder else { return }

        isConverting = true
        results.removeAll()
        showResults = false

        Task {
            var conversionResults: [ConversionResult] = []

            for fileURL in droppedFiles {
                do {
                    let outputURL = try ImageConverter.convert(
                        fileURL: fileURL,
                        to: selectedFormat,
                        quality: quality,
                        outputFolder: outputFolder
                    )
                    conversionResults.append(ConversionResult(
                        sourceURL: fileURL,
                        outputURL: outputURL,
                        success: true,
                        errorMessage: nil
                    ))
                } catch {
                    conversionResults.append(ConversionResult(
                        sourceURL: fileURL,
                        outputURL: nil,
                        success: false,
                        errorMessage: error.localizedDescription
                    ))
                }
            }

            await MainActor.run {
                results = conversionResults
                showResults = true
                isConverting = false
            }
        }
    }
}

#Preview {
    ContentView()
}
