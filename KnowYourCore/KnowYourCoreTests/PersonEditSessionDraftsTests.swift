import Foundation
@testable import KnowYourCore
import Testing

@MainActor struct PersonEditSessionDraftsTests {
    private func makePerson(full: Bool = true) -> Person {
        let p = Person(
            firstName: "Jane",
            lastName: "Doe",
            currentTitle: "Engineer",
            onboardDate: Date(),
            onboardTitle: "Engineer"
        )
        if full {
            // Interests
            p.interests.append(Interest(name: "Hiking", detail: "Alps"))
            p.interests.append(Interest(name: "Cooking", detail: nil))
            // Relationships
            p.relationships.append(Relationship(
                type: .other,
                name: "Alex",
                customLabel: nil,
                birthday: nil,
                anniversary: nil
            ))
            p.relationships.append(Relationship(
                type: .partner,
                name: "Sam",
                customLabel: "Fiance",
                birthday: nil,
                anniversary: nil
            ))
            // Employment history
            let company1 = EmploymentCompany(
                companyName: "Acme Corp",
                startDate: Date(timeIntervalSince1970: 1000),
                endDate: Date(timeIntervalSince1970: 2000),
                isCurrent: false
            )
            company1.roles.append(EmploymentRole(
                title: "Junior Dev",
                startDate: Date(timeIntervalSince1970: 1000),
                endDate: Date(timeIntervalSince1970: 1500)
            ))
            company1.roles.append(EmploymentRole(
                title: "Dev",
                startDate: Date(timeIntervalSince1970: 1500),
                endDate: Date(timeIntervalSince1970: 2000)
            ))
            let company2 = EmploymentCompany(
                companyName: "Beta LLC",
                startDate: Date(timeIntervalSince1970: 3000),
                endDate: nil,
                isCurrent: true
            )
            company2.roles.append(EmploymentRole(
                title: "Engineer",
                startDate: Date(timeIntervalSince1970: 3000),
                endDate: nil
            ))
            p.employmentHistory.append(company1)
            p.employmentHistory.append(company2)
        }
        return p
    }

    @Test func draftInitializationCopiesCollections() {
        let person = makePerson()
        let session = PersonEditSession(person: person)
        #expect(session.relationshipDrafts.count == person.relationships.count)
        #expect(session.interestDrafts.count == person.interests.count)
        #expect(session.employmentDrafts.count == person.employmentHistory.count)
        // Spot check nested roles
        for (companyDraft, companyModel) in zip(session.employmentDrafts, person.employmentHistory) {
            #expect(companyDraft.roles.count == companyModel.roles.count)
        }
        #expect(!session.isDirty(comparedTo: person))
    }

    @Test func dirtyWhenAddingNewInterest() {
        let person = makePerson()
        var session = PersonEditSession(person: person)
        session.interestDrafts.append(.init(name: "Climbing", detail: "Bouldering", isNew: true))
        #expect(session.isDirty(comparedTo: person))
    }

    @Test func dirtyWhenDeletingRelationship() throws {
        let person = makePerson()
        var session = PersonEditSession(person: person)
        try #require(!session.relationshipDrafts.isEmpty)
        session.relationshipDrafts[0].isDeleted = true
        #expect(session.isDirty(comparedTo: person))
    }

    @Test func dirtyWhenModifyingEmploymentRole() throws {
        let person = makePerson()
        var session = PersonEditSession(person: person)
        try #require(!session.employmentDrafts.isEmpty)
        try #require(!session.employmentDrafts[0].roles.isEmpty)
        session.employmentDrafts[0].roles[0].title = "Associate Dev"
        #expect(session.isDirty(comparedTo: person))
    }

    @Test func notDirtyAfterReorderingInterests() {
        // Reordering should not mark dirty because we normalize by id
        let person = makePerson()
        var session = PersonEditSession(person: person)
        // Reverse interest order
        session.interestDrafts.reverse()
        #expect(!session.isDirty(comparedTo: person))
    }

    @Test func dirtyWhenChangingCompanyIsCurrentFlag() throws {
        let person = makePerson()
        var session = PersonEditSession(person: person)
        try #require(!session.employmentDrafts.isEmpty)
        session.employmentDrafts[0].isCurrent.toggle()
        #expect(session.isDirty(comparedTo: person))
    }
}
