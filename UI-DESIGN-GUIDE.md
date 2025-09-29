# UI Design Guide - KnowYour

## Design Philosophy

The KnowYour application follows a clean, modern design approach that emphasizes:
- **Simplicity**: Clean interfaces that don't overwhelm users
- **Accessibility**: High contrast, readable text, and clear navigation
- **Consistency**: Uniform styling across all components and platforms
- **Professional**: Appropriate for workplace relationship management

## Color Scheme

### Primary Colors
- **Primary Blue**: `#007AFF` (iOS system blue)
- **Secondary Gray**: `#8E8E93` (iOS secondary label)
- **Background**: `#F2F2F7` (iOS system background)
- **Card Background**: `#FFFFFF` (iOS grouped background)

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

## Component Design Standards

### PersonCard Component
```swift
- Dimensions: Minimum 160pt width, adaptive height
- Corner Radius: 12pt
- Background: Full-bleed image with gradient overlay
- Text Overlay: Bottom-aligned with white text
- Shadow: 0pt offset, 4pt blur, 0.1 opacity black
- Interaction: Subtle scale animation (0.95) on press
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

## Platform-Specific Considerations

### iOS Design
- Use `NavigationView` with stack style
- Large navigation titles where appropriate
- System button styles and colors
- Sheet presentations for modals
- SF Symbols for iconography

### macOS Design  
- Accommodate window resizing
- Toolbar placement appropriate for desktop
- Keyboard navigation support
- Menu bar integration potential
- Larger click targets for mouse interaction

## Animation Guidelines

### Interaction Feedback
- **Button Press**: 0.1s ease-out scale to 0.95
- **Card Selection**: 0.2s ease-in-out with subtle highlight
- **Sheet Presentation**: System default slide animation
- **Loading States**: Subtle opacity pulse or skeleton screens

### Transition Timing
- **Quick**: 0.1-0.2s for immediate feedback
- **Standard**: 0.3s for view transitions
- **Slow**: 0.5s+ reserved for major state changes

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

## Development Guidelines

### SwiftUI Best Practices
- Use `@State` for local view state
- Use `@StateObject` for view-owned objects
- Use `@ObservedObject` for passed-in objects
- Prefer composition over complex single views

### Performance Considerations
- Use `LazyVGrid` for large person lists
- Implement image caching for profile photos
- Avoid expensive operations in view bodies
- Use `@ViewBuilder` for conditional content

### Testing Considerations
- Design views with testability in mind
- Use clear accessibility identifiers
- Structure views for easy unit testing
- Consider edge cases (empty data, long names, etc.)

---

*This design guide should be updated as the application evolves and new design patterns emerge. All team members should reference this guide when implementing new features or modifying existing UI components.*