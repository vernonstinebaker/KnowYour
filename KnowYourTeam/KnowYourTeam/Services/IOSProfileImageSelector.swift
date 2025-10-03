#if os(iOS)
import SwiftUI
import Combine
import PhotosUI
import UIKit
import KnowYourCore

/// iOS implementation of ProfileImageSelecting using PhotosPicker and UIImagePickerController
@MainActor
public final class IOSProfileImageSelector: ObservableObject, ProfileImageSelecting {
    @Published public var showingCamera = false
    @Published private var selectedPhotoItem: PhotosPickerItem?
    @Published private var capturedImage: UIImage?
    
    private var currentContinuation: CheckedContinuation<Data?, Error>?
    
    public init() {}
    
    public var supportsCameraCapture: Bool {
        UIImagePickerController.isSourceTypeAvailable(.camera)
    }
    
    public func selectImage() async throws -> Data? {
        return try await withCheckedThrowingContinuation { continuation in
            self.currentContinuation = continuation
            // Trigger PhotosPicker presentation via published property
            // The UI will observe selectedPhotoItem changes
        }
    }
    
    public func captureImage() async throws -> Data? {
        guard supportsCameraCapture else {
            throw ProfileImageSelectionError.unsupportedOperation
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            self.currentContinuation = continuation
            self.showingCamera = true
        }
    }
    
    // Called by UI when PhotosPicker selection changes
    public func handlePhotoSelection(_ item: PhotosPickerItem?) async {
        defer { currentContinuation = nil }
        
        guard let continuation = currentContinuation else { return }
        
        guard let item = item else {
            continuation.resume(returning: nil)
            return
        }
        
        do {
            guard let data = try await item.loadTransferable(type: Data.self) else {
                continuation.resume(throwing: ProfileImageSelectionError.invalidImageData)
                return
            }
            
            // Validate it's actually image data
            guard UIImage(data: data) != nil else {
                continuation.resume(throwing: ProfileImageSelectionError.invalidImageData)
                return
            }
            
            continuation.resume(returning: data)
        } catch {
            continuation.resume(throwing: ProfileImageSelectionError.unknownError(underlying: error))
        }
    }
    
    // Called by UI when camera capture completes
    public func handleCameraCapture(_ image: UIImage?) {
        defer { 
            currentContinuation = nil
            showingCamera = false
        }
        
        guard let continuation = currentContinuation else { return }
        
        guard let image = image else {
            continuation.resume(returning: nil)
            return
        }
        
        guard let data = ImageProcessing.imageToJPEGData(image, compressionQuality: 0.8) else {
            continuation.resume(throwing: ProfileImageSelectionError.invalidImageData)
            return
        }
        
        continuation.resume(returning: data)
    }
    
    // Called by UI when camera is cancelled
    public func handleCameraCancel() {
        defer { 
            currentContinuation = nil
            showingCamera = false
        }
        
        currentContinuation?.resume(returning: nil)
    }
}

/// SwiftUI view for presenting PhotosPicker
public struct PhotosPickerView: View {
    @ObservedObject private var selector: IOSProfileImageSelector
    @Binding private var selectedItem: PhotosPickerItem?
    
    public init(selector: IOSProfileImageSelector, selectedItem: Binding<PhotosPickerItem?>) {
        self.selector = selector
        self._selectedItem = selectedItem
    }
    
    public var body: some View {
        PhotosPicker(
            selection: $selectedItem,
            matching: .images,
            photoLibrary: .shared()
        ) {
            Text("Choose from Library")
        }
        .buttonStyle(.bordered)
        .onChange(of: selectedItem) { oldValue, newValue in
            Task {
                await selector.handlePhotoSelection(newValue)
            }
        }
    }
}

/// SwiftUI wrapper for camera capture
public struct CameraPickerView: UIViewControllerRepresentable {
    private let selector: IOSProfileImageSelector
    
    public init(selector: IOSProfileImageSelector) {
        self.selector = selector
    }
    
    public func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .camera
        picker.allowsEditing = true
        return picker
    }
    
    public func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    public func makeCoordinator() -> Coordinator {
        Coordinator(selector: selector)
    }
    
    public class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        private let selector: IOSProfileImageSelector
        
        init(selector: IOSProfileImageSelector) {
            self.selector = selector
        }
        
        public func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            let image = (info[.editedImage] as? UIImage) ?? (info[.originalImage] as? UIImage)
            selector.handleCameraCapture(image)
        }
        
        public func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            selector.handleCameraCancel()
        }
    }
}

#endif