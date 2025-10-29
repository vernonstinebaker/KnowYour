import SwiftUI
#if os(iOS)
import PhotosUI
import UIKit
#else
import AppKit
#endif
import KnowYourCore

#if os(iOS)
/// Simple camera view for iOS
struct CameraView: UIViewControllerRepresentable {
    let onCapture: (UIImage?) -> Void
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .camera
        picker.allowsEditing = true
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onCapture: onCapture)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onCapture: (UIImage?) -> Void
        
        init(onCapture: @escaping (UIImage?) -> Void) {
            self.onCapture = onCapture
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            let image = (info[.editedImage] as? UIImage) ?? (info[.originalImage] as? UIImage)
            onCapture(image)
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            onCapture(nil)
        }
    }
}
#endif

/// View for adding a new team member
struct AddPersonView: View {
    let onSave: (Person) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.profileImageSelector) private var imageSelector
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var currentTitle = ""
    @State private var profileImageData: Data?
    @State private var isSelectingImage = false
    
    // Platform-specific UI state  
#if os(iOS)
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var showingCamera = false
#endif
    
    var isFormValid: Bool {
        !firstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !lastName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !currentTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    @ViewBuilder
    private var profileImagePreview: some View {
        if let imageData = profileImageData,
            let platformImage = ImageProcessing.imageFromData(imageData) {
#if os(iOS)
            Image(uiImage: platformImage)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 80, height: 80)
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
#else
            Image(nsImage: platformImage)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 80, height: 80)
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
#endif
        } else {
            ZStack {
                Circle()
                    .fill(Color.gray.opacity(DesignTokens.Opacity.placeholderBackground))
                    .frame(width: 80, height: 80)
                    .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)

                Image(systemName: "person.fill")
                    .font(DesignTokens.Typography.scaledSystem(size: 30, weight: .regular, dynamicTypeSize: dynamicTypeSize))
                    .foregroundColor(.secondary)
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Photo") {
                    HStack {
                        // Profile image preview
                        profileImagePreview

                        // Photo selection buttons
                        VStack(alignment: .leading, spacing: 8) {
#if os(iOS)
                            if imageSelector.supportsCameraCapture {
                                Button("Take Photo") {
                                    Task {
                                        await capturePhoto()
                                    }
                                }
                                .buttonStyle(.bordered)
                            }

                            PhotosPicker(
                                selection: $selectedPhotoItem,
                                matching: .images,
                                photoLibrary: .shared()
                            ) {
                                Text("Choose from Library")
                            }
                            .buttonStyle(.bordered)
                            .onChange(of: selectedPhotoItem) { _, newItem in
                                Task {
                                    await handlePhotoSelection(newItem)
                                }
                            }
#else
                            Button("Choose Image...") {
                                Task {
                                    await selectPhoto()
                                }
                            }
                            .buttonStyle(.bordered)
#endif

                            if profileImageData != nil {
                                Button("Remove Photo") {
                                    profileImageData = nil
                                }
                                .foregroundColor(.red)
                                .font(.caption)
                            }
                        }
                    }
                     .padding(.vertical, 8)
                     .disabled(isSelectingImage)
                 }

                Section("Basic Information") {
                    TextField("First Name", text: $firstName)
                        .textContentType(.givenName)

                    TextField("Last Name", text: $lastName)
                        .textContentType(.familyName)

                    TextField("Job Title", text: $currentTitle)
                        .textContentType(.jobTitle)
                 }
              }
               .padding(DesignTokens.Spacing.xxl)
                .background(.ultraThinMaterial)
            .navigationTitle("Add Team Member")
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        savePerson()
                    }
                    .disabled(!isFormValid)
                }
            }
#else
            .toolbar {
                ToolbarItem {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem {
                    Button("Save") {
                        savePerson()
                    }
                    .disabled(!isFormValid)
                }
            }
#endif
#if os(iOS)
            .sheet(isPresented: $showingCamera) {
                CameraView { image in
                    handleCameraCapture(image)
                }
            }
#endif
        }
        .overlay(alignment: .bottom) {
            if let saveError = saveError {
                Text(saveError)
                    .font(.footnote)
                    .foregroundColor(.red)
                    .padding(DesignTokens.Spacing.s)
                    .background(.thinMaterial, in: Capsule())
//                    .overlay(Color.red.opacity(0.1))
//                    .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
                    .padding()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        #if os(macOS)
        .frame(minWidth: 450, minHeight: 300)
        #endif
    }
    
    @EnvironmentObject private var personService: PersonService
    @State private var isSaving = false
    @State private var saveError: String?
    
    // MARK: - Cross-Platform Background Colors


    private func savePerson() {
        guard !isSaving else { return }
        isSaving = true
        Task {
            do {
                let person = try await personService.addPerson(
                    firstName: firstName,
                    lastName: lastName,
                    title: currentTitle,
                    onboardDate: Date(),
                    imageData: profileImageData
                )
                onSave(person)
                await MainActor.run {
                    isSaving = false
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    saveError = error.localizedDescription
                    isSaving = false
                }
            }
        }
    }
    
    private func selectPhoto() async {
        isSelectingImage = true
        defer { isSelectingImage = false }
        
        do {
            profileImageData = try await imageSelector.selectImage()
        } catch {
            saveError = error.localizedDescription
        }
    }
    
    private func capturePhoto() async {
#if os(iOS)
        showingCamera = true
#else
        isSelectingImage = true
        defer { isSelectingImage = false }
        
        do {
            profileImageData = try await imageSelector.captureImage()
        } catch {
            saveError = error.localizedDescription
        }
#endif
    }
    
#if os(iOS)
    private func handlePhotoSelection(_ item: PhotosPickerItem?) async {
        guard let item = item else { return }
        
        isSelectingImage = true
        defer { isSelectingImage = false }
        
        do {
            guard let data = try await item.loadTransferable(type: Data.self) else {
                saveError = "Failed to load image data"
                return
            }
            
            // Validate it's actually image data
            guard ImageProcessing.imageFromData(data) != nil else {
                saveError = "Invalid image data"
                return
            }
            
            profileImageData = data
        } catch {
            saveError = error.localizedDescription
        }
    }
    
    private func handleCameraCapture(_ image: UIImage?) {
        showingCamera = false
        
        guard let image = image else { return }
        
        guard let data = ImageProcessing.imageToJPEGData(image, compressionQuality: 0.8) else {
            saveError = "Failed to process image"
            return
        }
        
        profileImageData = data
    }
#endif
}



// MARK: - Preview
#Preview {
    AddPersonView { person in
        // Person added successfully
    }
}
