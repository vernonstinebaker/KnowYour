import SwiftUI
import KnowYourCore

/// View for editing an existing team member
struct EditPersonView: View {
    @State private var person: Person
    
    @Environment(\.dismiss) private var dismiss
    
    init(person: Person) {
        self._person = State(initialValue: person)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Basic Information") {
                    TextField("First Name", text: $person.firstName)
                        .textContentType(.givenName)
                    
                    TextField("Last Name", text: $person.lastName)
                        .textContentType(.familyName)
                    
                    TextField("Job Title", text: $person.currentTitle)
                        .textContentType(.jobTitle)
                }
                
                Section("Additional Information") {
                    Text("More fields coming soon...")
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Edit \(person.displayName)")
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
                        // TODO: Save changes
                        dismiss()
                    }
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
                        // TODO: Save changes
                        dismiss()
                    }
                }
            }
#endif
        }
    }
}

// MARK: - Preview
#Preview {
    let samplePerson = Person(
        firstName: "John",
        lastName: "Doe",
        currentTitle: "Software Engineer",
        onboardDate: Date(),
        onboardTitle: "Engineer"
    )
    
    EditPersonView(person: samplePerson)
}
