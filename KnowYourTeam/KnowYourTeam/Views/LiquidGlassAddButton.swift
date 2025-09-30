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
                        .foregroundColor(.primary)
                        .frame(width: 60, height: 60)
                        .background(enhancedLiquidGlassBackground)
                        .overlay(enhancedLiquidGlassOverlay)
                        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
                }
                #if os(macOS)
                .menuStyle(.button)
                .menuIndicator(.hidden)
                #else
                .menuStyle(.borderlessButton)
                #endif
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 20)
        }
    }
    
    private var enhancedLiquidGlassBackground: some View {
        ZStack {
            // Base ultra-translucent material (like iOS search bar)
            Circle()
                .fill(.ultraThinMaterial)
            
            // Very subtle accent tint (much more transparent)
            Circle()
                .fill(Color.accentColor.opacity(0.15))
            
            // Subtle glass depth effect
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.2),
                            Color.white.opacity(0.1),
                            Color.clear,
                            Color.black.opacity(0.05)
                        ]),
                        center: .topLeading,
                        startRadius: 15,
                        endRadius: 35
                    )
                )
            
            // Very subtle inner highlight
            Circle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.25),
                            Color.clear
                        ]),
                        startPoint: .topLeading,
                        endPoint: .center
                    )
                )
                .frame(width: 25, height: 25)
                .offset(x: -6, y: -6)
        }
    }
    
    private var enhancedLiquidGlassOverlay: some View {
        ZStack {
            // Very subtle primary glass rim
            Circle()
                .stroke(.white.opacity(0.3), lineWidth: 1)
            
            // Ultra-subtle inner rim
            Circle()
                .stroke(.white.opacity(0.15), lineWidth: 0.5)
                .padding(1.5)
            
            // Minimal accent glow
            Circle()
                .stroke(Color.accentColor.opacity(0.2), lineWidth: 0.5)
                .padding(-0.5)
        }
    }
}