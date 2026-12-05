# KnowYourTeam

Transform yourself from being a good manager/friend to a **great** manager/friend.

## Overview

KnowYourTeam is a multiplatform application (macOS, iOS, iPadOS) designed to help you memorize and recognize the people in your life. Whether you're a team leader, manager, or simply someone who wants to be a better friend, KnowYourTeam empowers you to remember the details that matter most.

## Why KnowYourTeam?

Great leaders and friends don't just remember names—they remember what makes each person unique. KnowYourTeam helps you capture, organize, and act on the personal details that strengthen relationships and build trust.

## Key Features

### 🧠 **People Recognition & Memory**
- Store photos and key details about team members, friends, and colleagues
- Quick lookup and recognition tools
- Visual memory aids to help you remember faces and names

### 📅 **Important Dates & Events**
Never miss another important moment:
- **Work anniversaries** - Celebrate career milestones
- **Personal birthdays** - Remember the day that matters most to them
- **Wedding anniversaries** - Honor their special relationships
- **Relationship birthdays** - Remember their partner's, children's, or family members' birthdays
- **Custom events** - Track any date that's meaningful to them

### 🎯 **Personal Interests & Preferences**
- Hobbies and passions
- Favorite foods, drinks, or restaurants
- Career goals and aspirations
- Family details and relationships
- Personal achievements and milestones

### 🔔 **Smart Reminders**
- Proactive notifications for upcoming important dates
- Suggested actions and conversation starters
- Customizable reminder timing (days or weeks in advance)

### 💬 **Relationship Building Tools**
- Send congratulations messages
- Recognition suggestions for achievements
- Conversation starter ideas based on their interests
- Gift and gesture recommendations

## Platforms

- **macOS** - Full-featured desktop experience
- **iOS** - On-the-go access and quick updates
- **iPadOS** - Perfect balance of portability and functionality

## Getting Started

1. **Add People** - Start by adding the important people in your life
2. **Capture Details** - Record birthdays, anniversaries, interests, and preferences
3. **Set Reminders** - Configure notifications for important dates
4. **Take Action** - Use the app's suggestions to strengthen your relationships

## The Impact

By remembering and acting on the details that matter to others, you'll:
- Build stronger, more meaningful relationships
- Increase trust and loyalty within your team
- Demonstrate genuine care and attention
- Stand out as a leader who truly values people
- Create a more positive and connected environment

## Privacy & Security

Your relationship data is personal and important. KnowYourTeam is designed with privacy in mind:
- All data is stored locally on your devices
- Sync across your devices using your personal iCloud account
- No third-party data sharing
- You maintain complete control over your information

## Requirements

- **macOS**: macOS 14.0 or later
- **iOS**: iOS 16.0 or later
- **iPadOS**: iPadOS 16.0 or later

## Development

### Building the Project

1. **Prerequisites**:
   - Xcode 15.0 or later
   - macOS 14.0 or later for development
   - iOS 16.0 or later for testing

2. **Clone the Repository**:
   ```
   git clone <repo-url>
   cd KnowYour
   ```

3. **Open in Xcode**:
   - Open `KnowYourTeam.xcworkspace` in Xcode
   - Select the appropriate scheme (KnowYourTeam for iOS/macOS)

4. **Build**:
   - Select target device/simulator
   - Press Cmd+B to build

### Running Tests

**Testing Strategy**: Automated testing is focused on iOS platform only. macOS testing is performed manually to avoid platform-specific accessibility rendering differences.

1. **Unit Tests**:
   - In Xcode, go to Product > Test (or Cmd+U)
   - This runs all unit tests in KnowYourCoreTests and KnowYourTeamTests
   - Core logic tests run on both iOS and macOS to ensure business logic consistency

2. **UI Tests**:
   - Ensure an iOS simulator is selected (iPhone 17 Pro Max recommended)
   - Run UI tests from the test navigator or Product > Test
   - UI tests run exclusively on iOS Simulator

3. **Command Line**:
   ```
   # iOS automated tests (primary)
   xcodebuild test -workspace KnowYourTeam.xcworkspace -scheme KnowYourTeam -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max,OS=26.0'
   ```

4. **macOS Testing**:
   - Manual testing performed for macOS-specific features
   - Focus on platform-specific UI elements (menus, window management, etc.)

For detailed development guidelines, see `AGENTS.md`.

The authoritative, maintained feature & accessibility backlog now lives in `AGENTS.md` under "Feature Backlog (Canonical)". This README provides only a high‑level snapshot.

### Snapshot (See AGENTS.md for full detail)
- Core Active: macOS photo selection, share data flow redesign, profile edit mode
- UI Active: responsive headshot grid, selection UX refinement, adaptive profile layout
- Data Model: upcoming `BioField` extensible biographical entries, notifications & reminders system
- Accessibility: identifiers, VoiceOver audit, transparency & motion fallbacks

Refer to `AGENTS.md` for task status, sequencing rationale, and testing strategy.

## Repository visibility

Source for this project is intended to stay private on GitHub until it is ready for a wider release.

## License and support

This project is licensed under the MIT License (see LICENSE). The software is provided "as is", without warranty of any kind, including merchantability or fitness for a particular purpose. There is no guarantee of ongoing development, maintenance, or support.
