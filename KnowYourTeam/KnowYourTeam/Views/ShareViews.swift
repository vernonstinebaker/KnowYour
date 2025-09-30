import SwiftUI
import UniformTypeIdentifiers
import KnowYourCore

#if os(iOS)
import UIKit
#else
import AppKit
#endif

// MARK: - Share Content Model
// Using KnowYourCore.ShareContent instead of duplicate definition

// MARK: - Platform-specific Share Views

#if os(iOS)
struct IOSShareView: View {
    let shareContent: KnowYourCore.ShareContent
    @Environment(\.dismiss) private var dismiss
    @State private var showingDocumentPicker = false
    @State private var showingSystemShare = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 48))
                        .foregroundColor(.accentColor)
                    
                    Text("Share Team Data")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text(shareContent.text)
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding(.top)
                
                VStack(spacing: 16) {
                    // Save to Files button
                    Button {
                        showingDocumentPicker = true
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "folder")
                                .font(.title3)
                            Text("Save to Files")
                                .font(.body.weight(.medium))
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .foregroundColor(.primary)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(.white.opacity(0.2), lineWidth: 0.5)
                        )
                    }
                    
                    // Copy JSON button
                    Button {
                        copyToClipboard()
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "doc.on.doc")
                                .font(.title3)
                            Text("Copy JSON")
                                .font(.body.weight(.medium))
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .foregroundColor(.primary)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(.white.opacity(0.2), lineWidth: 0.5)
                        )
                    }
                    
                    // Share via System button
                    Button {
                        showingSystemShare = true
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.title3)
                            Text("Share via System")
                                .font(.body.weight(.medium))
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .foregroundColor(.primary)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(.white.opacity(0.2), lineWidth: 0.5)
                        )
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer()
            }
            .navigationTitle("Share")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.accentColor)
                }
            }
        }
        .fileExporter(
            isPresented: $showingDocumentPicker,
            document: JSONDocument(data: shareContent.jsonData),
            contentType: .json,
            defaultFilename: shareContent.fileName
        ) { result in
            switch result {
            case .success:
                dismiss()
            case .failure:
                // Handle error silently for now
                break
            }
        }
        .sheet(isPresented: $showingSystemShare) {
            if let fileURL = shareContent.fileURL {
                ShareSheet(activityItems: [fileURL])
            } else {
                // Fallback to sharing the JSON data directly
                ShareSheet(activityItems: [JSONDocument(data: shareContent.jsonData)])
            }
        }
    }
    
    private func copyToClipboard() {
        if let jsonString = String(data: shareContent.jsonData, encoding: .utf8) {
            UIPasteboard.general.string = jsonString
        }
        dismiss()
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#else
struct MacShareView: View {
    let shareContent: KnowYourCore.ShareContent
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Share Team Data")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text(shareContent.text)
                .foregroundColor(.secondary)
            
            VStack(spacing: 12) {
                Button("Save to File") {
                    saveToFile()
                }
                .buttonStyle(.borderedProminent)
                
                Button("Copy JSON") {
                    copyToClipboard()
                }
                .buttonStyle(.bordered)
                
                Button("Cancel") {
                    dismiss()
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(24)
        .frame(minWidth: 300)
    }
    
    private func saveToFile() {
        let savePanel = NSSavePanel()
        savePanel.allowedContentTypes = [.json]
        savePanel.nameFieldStringValue = shareContent.fileName
        
        if savePanel.runModal() == .OK, let url = savePanel.url {
            do {
                try shareContent.jsonData.write(to: url)
                dismiss()
            } catch {
                // Handle error
            }
        }
    }
    
    private func copyToClipboard() {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(String(data: shareContent.jsonData, encoding: .utf8) ?? "", forType: .string)
        dismiss()
    }
}
#endif

// MARK: - Supporting Types
struct JSONDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    
    let data: Data
    
    init(data: Data) {
        self.data = data
    }
    
    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        self.data = data
    }
    
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}