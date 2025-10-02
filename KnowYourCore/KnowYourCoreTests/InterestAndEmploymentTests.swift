import Testing
import Foundation
@testable import KnowYourCore

struct InterestTests {
    @Test func testInterestInitialization() async throws {
        let interest = Interest(name: "Photography", detail: "Landscape and portraits")
        #expect(interest.name == "Photography")
        #expect(interest.detail == "Landscape and portraits")
    }
    
    @Test func testInterestUpdateMutations() async throws {
        var interest = Interest(name: "Reading")
        interest.updateName("Reading Books")
        interest.updateDetail("Fiction and non-fiction")
        #expect(interest.name == "Reading Books")
        #expect(interest.detail == "Fiction and non-fiction")
    }
}

struct EmploymentModelTests {
    @Test func testEmploymentRoleInitialization() async throws {
        let start = Date()
        let role = EmploymentRole(title: "Engineer", startDate: start)
        #expect(role.title == "Engineer")
        #expect(role.startDate == start)
        #expect(role.endDate == nil)
        #expect(role.isCurrent == true)
    }
    
    @Test func testEmploymentCompanyInitialization() async throws {
        let start = Date()
        let company = EmploymentCompany(companyName: "Acme Corp", startDate: start, isCurrent: true)
        #expect(company.companyName == "Acme Corp")
        #expect(company.startDate == start)
        #expect(company.endDate == nil)
        #expect(company.isCurrent == true)
        #expect(company.roles.isEmpty)
    }
    
    @Test func testEmploymentCompanyWithRoles() async throws {
        let now = Date()
        let earlier = Calendar.current.date(byAdding: .month, value: -6, to: now)!
        let role1 = EmploymentRole(title: "Junior Engineer", startDate: earlier, endDate: now)
        let role2 = EmploymentRole(title: "Engineer", startDate: now)
        let company = EmploymentCompany(companyName: "Acme Corp", startDate: earlier, isCurrent: true, roles: [role1, role2])
        #expect(company.roles.count == 2)
        #expect(company.hasOpenRole == true)
    }
}

struct RelationshipEnhancementTests {
    @Test func testRelationshipCustomLabel() async throws {
        let rel = Relationship(type: .other, name: "Sam", customLabel: "Fiancé")
        #expect(rel.customLabel == "Fiancé")
        #expect(rel.displayLabel == "Fiancé")
        #expect(rel.description.contains("Fiancé Sam"))
    }
}

struct PersonProfileExtensionsTests {
    @Test func testPersonWithNewArraysDefaults() async throws {
        let p = Person(firstName: "A", lastName: "B", currentTitle: "Title", onboardDate: Date(), onboardTitle: "Title")
        #expect(p.employmentHistory.isEmpty)
        #expect(p.interests.isEmpty)
    }
    
    @Test func testPersonEncodingDecodingWithNewFields() async throws {
        let start = Date()
        let role = EmploymentRole(title: "Engineer", startDate: start)
        let company = EmploymentCompany(companyName: "Acme", startDate: start, isCurrent: true, roles: [role])
        let interest = Interest(name: "Chess")
        let person = Person(firstName: "First", lastName: "Last", currentTitle: "Engineer", onboardDate: start, onboardTitle: "Engineer", relationships: [], employmentHistory: [company], interests: [interest])
        let data = try JSONEncoder().encode(person)
        let decoded = try JSONDecoder().decode(Person.self, from: data)
        #expect(decoded.employmentHistory.count == 1)
        #expect(decoded.interests.count == 1)
        #expect(decoded.employmentHistory.first?.roles.count == 1)
    }
}
