import Testing
import SwiftUI
@testable import KnowYourCore

@Suite("Snapshot Tests - Lightweight UI Regression Detection")
struct SnapshotTests {
    
    @Test("Snapshot helper generates consistent hashes")
    @MainActor
    func snapshotHelperConsistency() async {
        let testView = Text("Hello World")
            .accessibilityIdentifier("test.label")
        
        let hash1 = SnapshotHelper.hash(of: testView)
        let hash2 = SnapshotHelper.hash(of: testView)
        
        #expect(hash1 == hash2, "Identical views should generate identical hashes")
        #expect(hash1.count == 64, "SHA256 hash should be 64 characters")
    }
    
    @Test("Structurally different views generate different hashes")
    @MainActor
    func structurallyDifferentViewsGenerateDifferentHashes() async {
        // These views have different structures, not just content
        let view1 = Text("Hello").font(.title)
        let view2 = VStack {
            Text("Hello")
            Text("World")
        }
        
        let hash1 = SnapshotHelper.hash(of: view1)
        let hash2 = SnapshotHelper.hash(of: view2)
        
        #expect(hash1 != hash2, "Structurally different views should generate different hashes")
    }
    
    @Test("Glass capsule style baseline snapshot")
    @MainActor
    func glassCapsuleStyleBaseline() async {
        // Test the core design token implementation  
        let testButton = Button("Test") {}
            .modifier(GlassCapsuleStyle())
            .accessibilityIdentifier("test.glass.button")
        
        let hash = SnapshotHelper.generateBaseline(
            for: testButton,
            name: "GlassCapsuleStyle"
        )
        
        #expect(!hash.isEmpty, "Should generate valid hash")
        #expect(hash.count == 64, "Should be SHA256 hash")
    }
    
    @Test("Team avatar view baseline snapshot")
    @MainActor
    func teamAvatarViewBaseline() async {
        // Test the team avatar component with different sizes
        let team = Team(name: "Engineering", color: .blue)
        
        let avatar = TeamAvatarView(team: team, size: 28)
            .accessibilityIdentifier("test.team.avatar")
        
        let hash = SnapshotHelper.generateBaseline(
            for: avatar,
            name: "TeamAvatarView"
        )
        
        #expect(!hash.isEmpty, "Should generate valid hash")
        #expect(hash.count == 64, "Should be SHA256 hash")
    }
}