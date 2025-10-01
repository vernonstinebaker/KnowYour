# UI Design Guide - KnowYour

## Target Platform & Design System

**Platform Target**: macOS 26 / iOS 26  
**Design System**: Liquid Glass Design Language

The KnowYour application follows Apple's modern Liquid Glass design approach that emphasizes:
- **Transparency & Depth**: Sophisticated material layers with subtle blur effects
- **Fluid Animations**: Smooth, natural transitions and micro-interactions
- **Accessibility**: High contrast, readable text, and clear navigation
- **Consistency**: Unified Liquid Glass styling across all components and platforms
- **Professional**: Appropriate for workplace relationship management with modern aesthetics

## Liquid Glass Design System

### Material Layers & Transparency
- **Base Blur**: `.thinMaterial` for proper blur foundation
- **Vibrancy Layer**: `.ultraThinMaterial` overlay for depth
- **Glass Capsules**: Multi-layered materials with gradient highlights
- **Depth Layers**: Radial gradients and stroke overlays for visual richness

### Liquid Glass Standards
- **Toolbar Elements**: Multi-layered approach with `.thinMaterial` + `.ultraThinMaterial.opacity(0.25)`
- **Interactive Elements**: `.regularMaterial` with gradient overlays and opacity 0.4-0.6
- **Stroke Overlays**: Linear gradient strokes with `Color.white.opacity(0.3)` maximum
- **Shadow Effects**: Subtle shadows with `black.opacity(0.1)` for depth
- **Highlight Effects**: Radial gradients from `topLeading` for glass reflection
- **Background Materials**: `.ultraThinMaterial.opacity(0.15)` for main interface elements

### Color Scheme
- **Primary Blue**: `#007AFF` (iOS system blue)
- **Secondary Gray**: `#8E8E93` (iOS secondary label)
- **Background**: Dynamic system backgrounds with gradient layers
- **Glass Elements**: Translucent materials with white/black gradient overlays

### Team Colors
Predefined team colors with consistent usage:
- Blue, Green, Orange, Red, Purple, Yellow, Pink, Indigo, Teal, Mint

### Accessibility Colors
- High contrast mode support
- Semantic colors (success, warning, error)
- Dynamic color support for light/dark modes

## Typography

### Font Hierarchy
- **Large Title**: `.largeTitle` - Navigation titles (iOS), 34pt San Francisco
- **Title**: `.title` - Section headers, 28pt San Francisco  
- **Title 2**: `.title2` - Card titles, 22pt San Francisco
- **Headline**: `.headline` - Emphasized body text, 17pt San Francisco Semibold
- **Body**: `.body` - Primary content text, 17pt San Francisco
- **Caption**: `.caption` - Secondary information, 12pt San Francisco

### Font Weights
- **Regular**: Default body text
- **Medium**: Section headers, buttons
- **Semibold**: Important titles, emphasized content
- **Bold**: Reserved for critical information only

## Layout & Spacing

### Grid System
- **Card Grid**: Adaptive columns with minimum 160pt width
- **Card Spacing**: 16pt between cards horizontally, 20pt vertically
- **Section Padding**: 16pt horizontal margins on mobile, 20pt on larger screens

### Spacing Scale
- **XS**: 4pt - Tight spacing within components
- **S**: 8pt - Related element spacing
- **M**: 16pt - Standard component spacing  
- **L**: 24pt - Section spacing
- **XL**: 32pt - Major section breaks

## Liquid Glass Component Standards

### Toolbar Capsules
```swift
- Background: .ultraThinMaterial.opacity(0.25)
- Shape: Capsule() with subtle definition
- Stroke: Color.white.opacity(0.3), lineWidth: 0.5 (optional)
- Padding: .horizontal(8), .vertical(4)
- Button Style: PlainButtonStyle()
- Icon Size: .system(size: 16, weight: .medium)
```

### PersonCard Component
```swift
- Dimensions: Adaptive (iOS: 120-160pt, macOS: 180pt width)
- Corner Radius: 12pt
- Background: Full-bleed image with gradient overlay
- Placeholder: Liquid Glass gradient with person.fill icon
- Text Overlay: Bottom-aligned with gradient fade
- Shadow: 0pt offset, 4pt blur, 0.1 opacity black
- Interaction: Subtle scale animation (0.95) on press
- Hover Effect: macOS hover state with scale/brightness
```

### Liquid Glass Buttons
```swift
- Background: .regularMaterial.opacity(0.4) + accentColor.opacity(0.8)
- Gradient Overlay: white.opacity(0.2) → clear → black.opacity(0.08)
- Stroke: Color.white.opacity(0.3), lineWidth: 0.5
- Shadow: accentColor.opacity(0.2), radius: 4, x: 0, y: 2
- Animation: easeInOut(duration: 0.15) scale to 0.95 on press
```

### Settings View
```swift
- Layout: Standard Form with grouped sections
- Toggle Controls: iOS standard toggle appearance
- Section Headers: System secondary text color
- Row Height: 44pt minimum touch target
```

### Navigation
```swift
- Navigation Title: Large title style on main views
- Toolbar Buttons: System blue color, standard sizing
- Sheet Presentation: Modal sheets for secondary actions
- Back Navigation: System-provided back button behavior
```

## Visual Hierarchy

### Information Architecture
1. **Primary**: Person name and current title
2. **Secondary**: Team affiliation, tenure information  
3. **Tertiary**: Personal details, relationships
4. **Quaternary**: Custom fields, historical data

### Card Content Priority
1. **Profile Image**: Primary visual element
2. **Name**: Most prominent text
3. **Current Title**: Secondary text information
4. **Additional Info**: Contextual overlay when needed

## Platform-Specific Liquid Glass Implementation

### iOS 26 Design
- **Navigation**: NavigationView with large titles and Liquid Glass toolbars
- **Materials**: System materials with ultra-thin transparency for toolbars
- **Interactions**: Touch-optimized with haptic feedback support
- **Adaptivity**: Dynamic sizing for iPad vs iPhone layouts
- **Icons**: SF Symbols with consistent sizing (16pt for toolbar, 18pt for buttons)

### macOS 26 Design  
- **Window Management**: Full Liquid Glass window chrome with blur effects
- **Toolbar Integration**: Principal placement with transparent capsules
- **Hover States**: Sophisticated hover effects with scale and brightness
- **Keyboard Navigation**: Full keyboard accessibility with visual focus indicators
- **Click Targets**: Larger targets (44pt minimum) optimized for mouse interaction
- **Materials**: Enhanced blur effects taking advantage of larger screen real estate

## Liquid Glass Animation Guidelines

### Micro-interactions
- **Button Press**: 0.15s easeInOut scale to 0.95
- **Card Selection**: 0.2s ease-in-out with subtle highlight
- **Toolbar Transitions**: 0.35s spring response, 0.8 dampingFraction
- **Selection Actions**: asymmetric insertion (scale + opacity), removal (opacity)
- **Hover Effects**: macOS hover with scale/brightness changes

### Material Animations
- **Glass Morphing**: Smooth material transitions between states
- **Blur Effects**: Progressive blur changes for depth perception
- **Gradient Shifts**: Subtle gradient animation for dynamic content
- **Shadow Movement**: Dynamic shadow following interaction states

### Transition Timing
- **Immediate**: 0.1-0.15s for button feedback
- **Standard**: 0.2-0.35s for view transitions
- **Complex**: 0.5s+ for major state changes with spring physics

## Accessibility Requirements

### Color Contrast
- Minimum 4.5:1 contrast ratio for normal text
- Minimum 3:1 contrast ratio for large text (18pt+)
- Test with both light and dark modes

### Text Sizing
- Support Dynamic Type sizing from XS to XXXL
- Maintain layout integrity across all sizes
- Ensure critical information remains visible

### Navigation
- Descriptive button labels and accessibility hints
- Logical focus order for keyboard/screen reader navigation
- Clear visual focus indicators

### Alternative Text
- Profile images: "Profile photo of [Name]"
- Icon buttons: Clear action descriptions
- Empty states: Helpful context for screen readers

## Data Display Guidelines

### Person Information Hierarchy
1. **Essential**: Name, title, profile image
2. **Important**: Team, start date, years of service
3. **Useful**: Age, birthday, relationships
4. **Optional**: Custom fields, title history

### Settings Configuration
- Allow users to control biographical information visibility
- Provide clear section groupings
- Use standard toggle controls for boolean settings
- Maintain settings persistence across app sessions

## Error States & Feedback

### Loading States
- Use system-provided activity indicators
- Show skeleton screens for card grids
- Provide clear loading context ("Loading team members...")

### Empty States
- Meaningful illustrations or SF Symbols
- Clear primary and secondary text
- Actionable next steps (Add button, guidance)
- Appropriate for both first-time and cleared data states

### Error Handling
- Non-intrusive error presentation
- Clear, actionable error messages
- Graceful degradation when services unavailable
- Retry mechanisms where appropriate

## Liquid Glass Development Guidelines

### SwiftUI Best Practices for Liquid Glass
- Use `@State` for local view state and animation triggers
- Use `@StateObject` for view-owned objects with lifecycle management
- Use `@ObservedObject` for passed-in objects with reactive updates
- Prefer composition with reusable Liquid Glass components
- Implement proper material layering with ZStack for depth

### Performance for Liquid Glass
- Use `LazyVGrid` for large person lists with optimized cell reuse
- Implement image caching for profile photos with memory management
- Avoid expensive operations in view bodies, especially with animations
- Use `@ViewBuilder` for conditional content with smooth transitions
- Optimize blur effects by limiting material complexity

### Liquid Glass Testing
- Test transparency levels across different background content
- Verify animations perform smoothly on target devices
- Test hover states and micro-interactions thoroughly
- Validate accessibility with VoiceOver and Dynamic Type
- Consider edge cases (empty data, long names, various image sizes)
- Test material rendering on both light and dark modes

### Liquid Glass Component Library
- **GlassAddButtonStyle**: Reusable floating action button style
- **LiquidGlassButton**: Primary action button with accent color
- **LiquidGlassMenuButton**: Menu button with dropdown functionality
- **SelectionToggleButton**: Toggle for selection modes with state colors
- **TeamGridToolbar**: Unified toolbar with transparent capsule design

## Liquid Glass Design Validation

### Compliance Checklist
- [ ] All toolbar elements use `.ultraThinMaterial.opacity(0.25)`
- [ ] Interactive buttons use `.regularMaterial.opacity(0.4)` with gradient overlays
- [ ] Background materials use `.ultraThinMaterial.opacity(0.15)` for main interface
- [ ] Stroke overlays use `Color.white.opacity(0.3)` maximum
- [ ] Animations follow timing guidelines (0.15s for buttons, 0.35s for transitions)
- [ ] Hover states implemented for macOS components
- [ ] Accessibility maintained with high contrast alternatives
- [ ] Performance tested with complex material layering

### Final Opacity Values (Phase 4 Implementation)
- **Toolbar Materials**: `.ultraThinMaterial.opacity(0.25)` - Enhanced from 0.05 for visibility
- **Background Materials**: `.ultraThinMaterial.opacity(0.15)` - Enhanced from 0.05 for main interface
- **Interactive Elements**: `.regularMaterial.opacity(0.4)` - Enhanced from 0.25 for better visibility
- **Selection Groups**: `.regularMaterial.opacity(0.3)` - Enhanced from 0.15 for action visibility
- **Team Pills**: `.regularMaterial.opacity(0.6)` - Enhanced from default for macOS visibility
- **Add Button**: `.regularMaterial.opacity(0.6)` - Enhanced from default for floating action

### Future Enhancements
- **Dynamic Materials**: Materials that adapt to content underneath
- **Advanced Blur**: Variable blur based on content density
- **Haptic Integration**: Enhanced haptic feedback for Liquid Glass interactions
- **Color Adaptation**: Dynamic color shifting based on background content
- **Gesture Enhancement**: Advanced gesture support for Liquid Glass manipulation

---

*This design guide targets macOS 26/iOS 26 with Liquid Glass design language. All team members should reference this guide when implementing new features or modifying existing UI components to ensure consistent Liquid Glass implementation across the application.*