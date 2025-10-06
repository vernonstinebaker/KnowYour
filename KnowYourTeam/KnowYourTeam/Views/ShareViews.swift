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
            VStack(spacing: DesignTokens.Spacing.xxl) {
                VStack(spacing: DesignTokens.Spacing.s) {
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
                
                VStack(spacing: DesignTokens.Spacing.l) {
                    // Save to Files button
                    Button {
                        showingDocumentPicker = true
                    } label: {
                        HStack(spacing: DesignTokens.Spacing.m) {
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
                        .padding(.horizontal, DesignTokens.Spacing.xl)
                        .padding(.vertical, DesignTokens.Spacing.l)
                        .background(
                            ZStack {
                                // Base material with refined opacity
                                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                    .fill(.thinMaterial)
                                
                                // Sophisticated gradient overlay
                                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                    .fill(
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                Color.white.opacity(0.15),
                                                Color.white.opacity(0.08),
                                                Color.clear,
                                                Color.black.opacity(0.04)
                                            ]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                
                                // Subtle accent color tint
                                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                    .fill(Color.accentColor.opacity(0.03))
                            }
                        )
                        .overlay(
                            ZStack {
                                // Primary stroke with refined opacity
                                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                    .stroke(Color.white.opacity(0.18), lineWidth: 0.5)
                                
                                // Inner highlight for depth
                                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                    .stroke(Color.white.opacity(0.15), lineWidth: 0.25)
                                    .padding(0.5)
                            }
                        )
                    }
                    
                    // Copy JSON button
                    Button {
                        copyToClipboard()
                    } label: {
                        HStack(spacing: DesignTokens.Spacing.m) {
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
                        .padding(.horizontal, DesignTokens.Spacing.xl)
                        .padding(.vertical, DesignTokens.Spacing.l)
                        .background(
                            ZStack {
                                // Base material with refined opacity
                                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                    .fill(.thinMaterial)
                                
                                // Sophisticated gradient overlay
                                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                    .fill(
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                Color.white.opacity(0.15),
                                                Color.white.opacity(0.08),
                                                Color.clear,
                                                Color.black.opacity(0.04)
                                            ]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                
                                // Subtle accent color tint
                                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                    .fill(Color.accentColor.opacity(0.03))
                            }
                        )
                        .overlay(
                            ZStack {
                                // Primary stroke with refined opacity
                                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                    .stroke(Color.white.opacity(0.18), lineWidth: 0.5)
                                
                                // Inner highlight for depth
                                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                    .stroke(Color.white.opacity(0.15), lineWidth: 0.25)
                                    .padding(0.5)
                            }
                        )
                    }
                    
                    // Share via System button
                    Button {
                        showingSystemShare = true
                    } label: {
                        HStack(spacing: DesignTokens.Spacing.m) {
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
                        .padding(.horizontal, DesignTokens.Spacing.xl)
                        .padding(.vertical, DesignTokens.Spacing.l)
                        .background(
                            ZStack {
                                // Base material with refined opacity
                                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                    .fill(.thinMaterial)
                                
                                // Sophisticated gradient overlay
                                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                    .fill(
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                Color.white.opacity(0.15),
                                                Color.white.opacity(0.08),
                                                Color.clear,
                                                Color.black.opacity(0.04)
                                            ]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                
                                // Subtle accent color tint
                                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                    .fill(Color.accentColor.opacity(0.03))
                            }
                        )
                        .overlay(
                            ZStack {
                                // Primary stroke with refined opacity
                                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                    .stroke(Color.white.opacity(0.18), lineWidth: 0.5)
                                
                                // Inner highlight for depth
                                RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                    .stroke(Color.white.opacity(0.15), lineWidth: 0.25)
                                    .padding(0.5)
                            }
                        )
                    }
                }
                .padding(.horizontal, DesignTokens.Spacing.xxl)
                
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
        VStack(spacing: DesignTokens.Spacing.xl) {
            Text("Share Team Data")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text(shareContent.text)
                .foregroundColor(.secondary)
            
            VStack(spacing: 12) {
                Button("Save to File") {
                    saveToFile()
                }
                .buttonStyle(ShareButtonStyle(prominent: true))
                
                Button("Copy JSON") {
                    copyToClipboard()
                }
                .buttonStyle(ShareButtonStyle(prominent: false))
                
                Button("Cancel") {
                    dismiss()
                }
                .buttonStyle(ShareButtonStyle(prominent: false))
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

struct ShareButtonStyle: ButtonStyle {
    let prominent: Bool
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.medium))
            .foregroundColor(prominent ? .white : .primary)
            .padding(.horizontal, DesignTokens.Spacing.xl)
            .padding(.vertical, DesignTokens.Spacing.s)
            .background(backgroundView(isPressed: configuration.isPressed))
            .overlay(overlayView)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(reduceMotion ? nil : .spring(response: 0.25, dampingFraction: 0.75), value: configuration.isPressed)
    }
    
    @ViewBuilder
    private func backgroundView(isPressed: Bool) -> some View {
        if prominent {
            ZStack {
                // Base material with Apple Photos-level opacity
                Capsule()
                    .fill(.thinMaterial)
                
                // Accent color overlay
                Capsule()
                    .fill(Color.accentColor.opacity(0.8))
                
                // Sophisticated gradient for depth
                Capsule()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.white.opacity(0.15),
                                Color.white.opacity(0.05),
                                Color.clear,
                                Color.black.opacity(0.06)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
        } else {
            ZStack {
                // Base material with Apple Photos-level opacity
                Capsule()
                    .fill(.thinMaterial)
                
                // Sophisticated gradient overlay
                Capsule()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.white.opacity(0.15),
                                Color.white.opacity(0.08),
                                Color.clear,
                                Color.black.opacity(0.04)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
        }
    }
    
    private var overlayView: some View {
        Capsule()
            .stroke(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.white.opacity(0.25),
                        Color.white.opacity(0.1),
                        Color.clear
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 0.5
            )
    }
}