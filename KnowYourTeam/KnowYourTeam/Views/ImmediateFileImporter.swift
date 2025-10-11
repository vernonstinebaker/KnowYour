import SwiftUI
import UniformTypeIdentifiers

/// Presents a SwiftUI fileImporter immediately upon view appearance, in a reusable, declarative way.
///
/// Usage:
///     AnyView()
///         .presentFileImporter(allowedContentTypes: [.json]) { result in ... }
struct ImmediateFileImporter: ViewModifier {
    let allowedContentTypes: [UTType]
    let onCompletion: (Result<[URL], Error>) -> Void

    // Internal state to drive the actual fileImporter
    @State private var showPicker = false

    func body(content: Content) -> some View {
        content
            .fileImporter(
                isPresented: $showPicker,
                allowedContentTypes: allowedContentTypes,
                allowsMultipleSelection: false
            ) { result in
                onCompletion(result)
            }
            // Use task instead of onAppear for "once" semantics and better reentrancy
            .task {
                // Present only once on first appearance
                if !showPicker {
                    showPicker = true
                }
            }
    }
}

private struct ControlledFileImporter: ViewModifier {
    @Binding var isPresented: Bool
    let allowedContentTypes: [UTType]
    let onCompletion: (Result<[URL], Error>) -> Void

    func body(content: Content) -> some View {
        content
            .fileImporter(
                isPresented: $isPresented,
                allowedContentTypes: allowedContentTypes,
                allowsMultipleSelection: false
            ) { result in
                onCompletion(result)
            }
    }
}

extension View {
    /// Declarative helper to immediately present a file importer when this view appears.
    func presentFileImporter(
        allowedContentTypes: [UTType],
        onCompletion: @escaping (Result<[URL], Error>) -> Void
    ) -> some View {
        self.modifier(
            ImmediateFileImporter(
                allowedContentTypes: allowedContentTypes,
                onCompletion: onCompletion
            )
        )
    }

    /// Binding-driven helper for programmatic presentation without an intermediate sheet.
    func presentFileImporter(
        isPresented: Binding<Bool>,
        allowedContentTypes: [UTType],
        onCompletion: @escaping (Result<[URL], Error>) -> Void
    ) -> some View {
        self.modifier(
            ControlledFileImporter(
                isPresented: isPresented,
                allowedContentTypes: allowedContentTypes,
                onCompletion: onCompletion
            )
        )
    }
}
