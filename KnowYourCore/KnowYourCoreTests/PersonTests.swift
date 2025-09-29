import Testing
import Foundation
@testable import KnowYourCore

struct PersonTests {
    
    @Test func testPersonInitialization() async throws {
        let person = Person(
            firstName: "John",
            lastName: "Doe",
            currentTitle: "Software Engineer",
            onboardDate: Date(),
            onboardTitle: "Junior Developer"
        )
        
        #expect(person.firstName == "John")
        #expect(person.lastName == "Doe")
        #expect(person.currentTitle == "Software Engineer")
        #expect(person.onboardTitle == "Junior Developer")
        #expect(person.displayName == "John")
        #expect(person.fullName == "John Doe")
        #expect(person.relationships.isEmpty)
        #expect(person.customFields.isEmpty)
        #expect(person.titleHistory.isEmpty)
    }
    
    @Test func testPersonWithPreferredName() async throws {
        let person = Person(
            firstName: "Jonathan",
            lastName: "Smith",
            preferredName: "Jon",
            currentTitle: "Manager",
            onboardDate: Date(),
            onboardTitle: "Associate"
        )
        
        #expect(person.displayName == "Jon")
        #expect(person.fullName == "Jonathan Smith")
    }
    
    @Test func testPersonWithMiddleName() async throws {
        let person = Person(
            firstName: "John",
            middleName: "Michael",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Junior"
        )
        
        #expect(person.fullName == "John Michael Doe")
    }
    
    @Test func testPersonAge() async throws {
        let calendar = Calendar.current
        let birthDate = calendar.date(byAdding: .year, value: -30, to: Date())!
        
        let person = Person(
            firstName: "Jane",
            lastName: "Smith",
            currentTitle: "Designer",
            onboardDate: Date(),
            onboardTitle: "Junior Designer",
            birthday: birthDate
        )
        
        #expect(person.age == 30)
    }
    
    @Test func testPersonYearsWithCompany() async throws {
        let calendar = Calendar.current
        let onboardDate = calendar.date(byAdding: .year, value: -3, to: Date())!
        
        let person = Person(
            firstName: "Bob",
            lastName: "Johnson",
            currentTitle: "Senior Engineer",
            onboardDate: onboardDate,
            onboardTitle: "Engineer"
        )
        
        #expect(person.yearsWithCompany == 3)
    }
    
    @Test func testUpdateTitle() async throws {
        var person = Person(
            firstName: "Alice",
            lastName: "Brown",
            currentTitle: "Junior Developer",
            onboardDate: Date(),
            onboardTitle: "Junior Developer"
        )
        
        let promotionDate = Date()
        person.updateTitle("Senior Developer", effectiveDate: promotionDate)
        
        #expect(person.currentTitle == "Senior Developer")
        #expect(person.titleHistory.count == 1)
        #expect(person.titleHistory.first?.title == "Junior Developer")
        #expect(person.titleHistory.first?.endDate == promotionDate)
    }
    
    @Test func testCustomFields() async throws {
        var person = Person(
            firstName: "Charlie",
            lastName: "Wilson",
            currentTitle: "Product Manager",
            onboardDate: Date(),
            onboardTitle: "Associate PM"
        )
        
        person.setCustomField("Department", value: .text("Engineering"))
        person.setCustomField("Employee ID", value: .number(12345))
        person.setCustomField("Remote", value: .boolean(true))
        
        #expect(person.customFields.count == 3)
        #expect(person.customFields["Department"]?.stringValue == "Engineering")
        #expect(person.customFields["Employee ID"]?.numberValue == 12345)
        #expect(person.customFields["Remote"]?.boolValue == true)
        
        person.removeCustomField("Department")
        #expect(person.customFields.count == 2)
        #expect(person.customFields["Department"] == nil)
    }
    
    @Test func testRelationships() async throws {
        var person = Person(
            firstName: "David",
            lastName: "Miller",
            currentTitle: "Director",
            onboardDate: Date(),
            onboardTitle: "Manager"
        )
        
        let spouse = Relationship(
            type: .spouse,
            name: "Sarah Miller",
            anniversary: Date()
        )
        
        let child = Relationship(
            type: .child,
            name: "Emma Miller",
            birthday: Date()
        )
        
        person.addRelationship(spouse)
        person.addRelationship(child)
        
        #expect(person.relationships.count == 2)
        #expect(person.relationships.contains { $0.name == "Sarah Miller" })
        #expect(person.relationships.contains { $0.name == "Emma Miller" })
        
        person.removeRelationship(withId: spouse.id)
        #expect(person.relationships.count == 1)
        #expect(!person.relationships.contains { $0.name == "Sarah Miller" })
    }
}