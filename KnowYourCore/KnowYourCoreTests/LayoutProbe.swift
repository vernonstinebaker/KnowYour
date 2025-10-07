import SwiftUI

/// Helper for probing layout information in UI tests
/// Captures size and position data for verification
public struct LayoutProbe {
    public let size: CGSize
    public let origin: CGPoint
    public let frame: CGRect
    
    public init(size: CGSize, origin: CGPoint) {
        self.size = size
        self.origin = origin
        self.frame = CGRect(origin: origin, size: size)
    }
}

/// View modifier that captures layout information
public struct LayoutProbeModifier: ViewModifier {
    @Binding var probe: LayoutProbe?
    
    public func body(content: Content) -> some View {
        content
            .background(
                GeometryReader { geometry in
                    Color.clear
                        .onAppear {
                            let frame = geometry.frame(in: .global)
                            probe = LayoutProbe(size: frame.size, origin: frame.origin)
                        }
                        .onChange(of: geometry.frame(in: .global)) { _, newFrame in
                            probe = LayoutProbe(size: newFrame.size, origin: newFrame.origin)
                        }
                }
            )
    }
}

public extension View {
    /// Attach a layout probe to capture size and position
    func layoutProbe(_ probe: Binding<LayoutProbe?>) -> some View {
        modifier(LayoutProbeModifier(probe: probe))
    }
}