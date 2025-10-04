import Testing
import SwiftUI
@testable import KnowYourCore

@Suite("Snapshot Tests - Lightweight UI Regression Detection")
struct SnapshotTests {
    
    @Test("Snapshot helper generates consistent hashes")
    func snapshotHelperConsistency() {
        let testView = Text("Hello World")
            .accessibilityIdentifier("test.label")
        
        let hash1 = SnapshotHelper.hash(of: testView)
        let hash2 = SnapshotHelper.hash(of: testView)
        
        #expect(hash1 == hash2, "Identical views should generate identical hashes")
        #expect(hash1.count == 64, "SHA256 hash should be 64 characters")
    }
    
    @Test("Structurally different views generate different hashes")
    func structurallyDifferentViewsGenerateDifferentHashes() {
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
    func glassCapsuleStyleBaseline() {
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
    
    @Test("Liquid glass sheet background baseline")
    func liquidGlassSheetBackgroundBaseline() {
        // Test the liquid glass sheet background component
        let testSheet = Rectangle()
            .frame(width: 300, height: 200)
            .background(LiquidGlassSheetBackground())
            .accessibilityIdentifier("test.sheet.background")
        
        let hash = SnapshotHelper.generateBaseline(
            for: testSheet,
            name: "LiquidGlassSheetBackground"
        )
        
        #expect(!hash.isEmpty, "Should generate valid hash")
    }
}