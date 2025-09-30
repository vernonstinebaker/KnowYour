import SwiftUI

struct LiquidGlassAddButton: View {
    @Binding var showingAddPerson: Bool
    @Binding var showingAddTeam: Bool
    
    var body: some View {
        VStack {
            Spacer()
            
            HStack {
                Spacer()
                
                Menu {
                    Button {
                        showingAddPerson = true
                    } label: {
                        Label("Add Person", systemImage: "person.fill.badge.plus")
                    }
                    
                    Button {
                        showingAddTeam = true
                    } label: {
                        Label("Add Team", systemImage: "person.3.sequence.fill")
                    }
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.white)
                        .frame(width: 60, height: 60)
                        .background(liquidGlassBackground)
                        .overlay(liquidGlassOverlay)
                        .shadow(color: .accentColor.opacity(0.25), radius: 12, x: 0, y: 6)
                        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
                }
                .menuStyle(.borderlessButton)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 20)
        }
    }
    
    private var liquidGlassBackground: some View {
        ZStack {
            // Base translucent material
            Circle()
                .fill(.regularMaterial)
            
            // Accent color overlay with transparency
            Circle()
                .fill(Color.accentColor.opacity(0.8))
            
            // Glass highlight
            Circle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.3),
                            Color.clear,
                            Color.black.opacity(0.1)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
    }
    
    private var liquidGlassOverlay: some View {
        Circle()
            .stroke(.white.opacity(0.4), lineWidth: 1)
    }
}