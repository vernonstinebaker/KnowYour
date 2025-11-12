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

// MARK: - Legacy platform-specific share views have been removed. Use ShareExportView instead.

#if os(iOS)
@available(*, deprecated, message: "Use ShareExportView instead")
struct IOSShareView: View {
    let shareContent: KnowYourCore.ShareContent
    @Environment(\.dismiss) private var dismiss
     @State private var showingDocumentPicker = false
     @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var showingSystemShare = false
    @State private var exportError: String?
    
    var body: some View {
        NavigationView {
            VStack(spacing: DesignTokens.Spacing.xxl) {
                VStack(spacing: DesignTokens.Spacing.s) {
                    Image(systemName: "square.and.arrow.up")
                         .font(DesignTokens.Typography.scaledSystem(size: 48, weight: .regular, dynamicTypeSize: dynamicTypeSize))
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
                          guard canExportData() else {
                              exportError = "Unable to export: Invalid data or filename"
                              return
                          }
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
                                      .fill(DesignTokens.Gradients.cardBackground)
                                  
                                  // Subtle accent color tint
                                  RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                      .fill(Color.accentColor.opacity(DesignTokens.Opacity.accentTint))
                              }
                          )
                          .overlay(
                              ZStack {
                                  // Primary stroke with refined opacity
                                  RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                      .stroke(Color.white.opacity(DesignTokens.Opacity.strokePrimary), lineWidth: 0.5)
                                  
                                  // Inner highlight for depth
                                  RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                      .stroke(Color.white.opacity(DesignTokens.Opacity.strokeSecondary), lineWidth: 0.25)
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
                                      .fill(DesignTokens.Gradients.cardBackground)
                                  
                                  // Subtle accent color tint
                                  RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                      .fill(Color.accentColor.opacity(DesignTokens.Opacity.accentTint))
                              }
                          )
                          .overlay(
                              ZStack {
                                  // Primary stroke with refined opacity
                                  RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                      .stroke(Color.white.opacity(DesignTokens.Opacity.strokePrimary), lineWidth: 0.5)
                                  
                                  // Inner highlight for depth
                                  RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                      .stroke(Color.white.opacity(DesignTokens.Opacity.strokeSecondary), lineWidth: 0.25)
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
                                      .fill(DesignTokens.Gradients.cardBackground)
                                  
                                  // Subtle accent color tint
                                  RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                      .fill(Color.accentColor.opacity(DesignTokens.Opacity.accentTint))
                              }
                          )
                          .overlay(
                              ZStack {
                                  // Primary stroke with refined opacity
                                  RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                      .stroke(Color.white.opacity(DesignTokens.Opacity.strokePrimary), lineWidth: 0.5)
                                  
                                  // Inner highlight for depth
                                  RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)
                                      .stroke(Color.white.opacity(DesignTokens.Opacity.strokeSecondary), lineWidth: 0.25)
                                      .padding(0.5)
                              }
                          )
                      }
                }
                .padding(.horizontal, DesignTokens.Spacing.xxl)
                
                // Error display
                if let exportError = exportError {
                    Text(exportError)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.horizontal)
                        .multilineTextAlignment(.center)
                }
                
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
            case .success(let url):
                print("Successfully saved to: \(url)")
                dismiss()
            case .failure(let error):
                print("Export failed: \(error.localizedDescription)")
                exportError = "Failed to save file: \(error.localizedDescription)"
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
    
    private func canExportData() -> Bool {
        return !shareContent.jsonData.isEmpty && 
               shareContent.fileName.hasSuffix(".json") &&
               shareContent.fileName.count > 4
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
@available(*, deprecated, message: "Use ShareExportView instead")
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
        .padding(DesignTokens.Spacing.xxl)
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
        let fileWrapper = FileWrapper(regularFileWithContents: data)
        return fileWrapper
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
            .animation(reduceMotion ? nil : DesignTokens.Animation.springQuick, value: configuration.isPressed)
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
                     .fill(Color.accentColor.opacity(DesignTokens.Opacity.accentTintProminent))
                
                // Sophisticated gradient for depth
                Capsule()
                    .fill(DesignTokens.Gradients.shareButtonGlass)
            }
        } else {
            ZStack {
                // Base material with Apple Photos-level opacity
                Capsule()
                    .fill(.thinMaterial)
                
                // Sophisticated gradient overlay
                Capsule()
                    .fill(DesignTokens.Gradients.cardBackground)
            }
        }
    }
    
    private var overlayView: some View {
        Capsule()
            .stroke(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.white.opacity(DesignTokens.Opacity.gradientHighlightTop),
                        Color.white.opacity(DesignTokens.Opacity.gradientHighlightBottom),
                        Color.clear
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 0.5
            )
    }
}
