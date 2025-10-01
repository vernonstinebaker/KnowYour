import SwiftUI
#if os(iOS)
import PhotosUI
import UIKit
#else
import AppKit
#endif
import KnowYourCore

/// View for adding a new team member
struct AddPersonView: View {
    let onSave: (Person) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var currentTitle = ""
#if os(iOS)
    @State private var profileImage: UIImage?
#else
    @State private var profileImage: NSImage?
#endif
#if os(iOS)
    @State private var showingCamera = false
    @State private var selectedPhotoItem: PhotosPickerItem?
#endif
    
    var isFormValid: Bool {
        !firstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !lastName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !currentTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        NavigationStack {
            Form {
#if os(iOS)
                Section("Photo") {
                    HStack {
                        // Profile image preview
                        if let profileImage = profileImage {
                            Image(uiImage: profileImage)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 80, height: 80)
                                .clipShape(Circle())
                        } else {
                            ZStack {
                                Circle()
                                    .fill(Color(.systemGray5))
                                    .frame(width: 80, height: 80)
                                
                                Image(systemName: "person.fill")
                                    .font(.system(size: 30))
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Button("Take Photo") {
                                showingCamera = true
                            }
                            .buttonStyle(.bordered)
                            
                            PhotosPicker(
                                selection: $selectedPhotoItem,
                                matching: .images,
                                photoLibrary: .shared()
                            ) {
                                Text("Choose from Library")
                            }
                            .buttonStyle(.bordered)
                            
                            if profileImage != nil {
                                Button("Remove Photo") {
                                    profileImage = nil
                                }
                                .foregroundColor(.red)
                                .font(.caption)
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
#endif
                
                Section("Basic Information") {
                    TextField("First Name", text: $firstName)
                        .textContentType(.givenName)
                    
                    TextField("Last Name", text: $lastName)
                        .textContentType(.familyName)
                    
                    TextField("Job Title", text: $currentTitle)
                        .textContentType(.jobTitle)
                }
            }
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
                    profileImage = image
                }
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                Task {
                    if let newItem = newItem {
                        if let data = try? await newItem.loadTransferable(type: Data.self) {
                            if let image = UIImage(data: data) {
                                profileImage = image
                            }
                        }
                    }
                }
            }
#endif
        }
        .overlay(alignment: .bottom) {
            if let saveError = saveError {
                Text(saveError)
                    .font(.footnote)
                    .foregroundColor(.red)
                    .padding(8)
                    .background(.thinMaterial, in: Capsule())
                    .padding()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        #if os(macOS)
        .frame(minWidth: 400, minHeight: 300)
        #endif
    }
    
    @EnvironmentObject private var personService: PersonService
    @State private var isSaving = false
    @State private var saveError: String?

    private func savePerson() {
        guard !isSaving else { return }
        isSaving = true
        let imageData = profileImageToData(profileImage)
        Task {
            do {
                let person = try await personService.addPerson(
                    firstName: firstName,
                    lastName: lastName,
                    title: currentTitle,
                    onboardDate: Date(),
                    imageData: imageData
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
}

private func profileImageToData(_ image: Any?) -> Data? {
    #if os(iOS)
    guard let uiImage = image as? UIImage else { return nil }
    return uiImage.jpegData(compressionQuality: 1.0)
    #else
    guard let nsImage = image as? NSImage else { return nil }
    guard let tiffData = nsImage.tiffRepresentation,
          let bitmap = NSBitmapImageRep(data: tiffData) else { return nil }
    return bitmap.representation(using: .jpeg, properties: [.compressionFactor: 1.0])
    #endif
}

#if os(iOS)
// MARK: - Camera View
struct CameraView: UIViewControllerRepresentable {
    let onImageCaptured: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .camera
        picker.allowsEditing = true
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraView
        
        init(_ parent: CameraView) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let editedImage = info[.editedImage] as? UIImage {
                parent.onImageCaptured(editedImage)
            } else if let originalImage = info[.originalImage] as? UIImage {
                parent.onImageCaptured(originalImage)
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
#endif

// MARK: - Preview
#Preview {
    AddPersonView { person in
        // Person added successfully
    }
}