# Todo Hackathon - Daily Task Management App

A feature-rich iOS todo application built with SwiftUI and Core Data, designed to help users manage their daily tasks efficiently with elegant theming and smart notifications.

## 📱 Features

- **Task Management**: Create, complete, and delete tasks with ease
- **Expiration Tracking**: Tasks automatically expire at the end of the day (11:59 PM)
- **Time Remaining**: Visual countdown showing how long until tasks expire
- **Completion Tracking**: Track completed vs remaining tasks with statistics
- **Theme Customization**: 7 color themes (Blue, Purple, Pink, Green, Orange, Red, Teal)
- **Dark/Light Mode**: Toggle between light and dark app modes with adaptive secondary colors
- **Smart Notifications**: Haptic feedback for all interactions
- **Daily Reset**: Automatic cleanup of expired tasks at midnight
- **Persistent Storage**: All data persists using Core Data

---

## 🎯 Overall Approach

### Architecture
The app follows **MVVM (Model-View-ViewModel)** architecture pattern ensuring clean separation of concerns:

- **Models** (`TodoTask`): Core Data entity representing individual tasks
- **ViewModels** (`TodoViewModel`): Business logic for task management and state handling
- **Views** (`ContentView`, `TaskRowView`, etc.): SwiftUI components for UI
- **Utils** (`ThemeManager`, `DateUtils`, etc.): Shared utilities and managers

### Data Flow
1. **Core Data Backend**: Persistent storage with in-memory database option for testing
2. **Reactive UI**: SwiftUI `@Published` properties trigger UI updates automatically
3. **State Management**: `TodoViewModel` acts as single source of truth for task data
4. **Theme System**: `ThemeManager` with singleton pattern ensures consistent theming across app

### Key Components

#### TodoViewModel
- Manages task lifecycle (create, read, update, delete)
- Filters tasks by status (completed/incomplete)
- Calculates statistics (counts, percentages)
- Handles daily reset logic
- iOS 16+ compatible main actor concurrency

#### ThemeManager
- Centralized theme and color scheme management
- Supports light/dark mode with dynamic secondary colors
- Persistence via UserDefaults
- Cached theme colors for performance

#### DateUtils
- Centralized date calculations and formatting
- Task expiration logic (end of day = 23:59:59)
- Human-readable time formatting ("2h 30m left")

---

## 🔑 Key Decisions & Tradeoffs

### 1. **Core Data for Persistence**
**Decision**: Used Core Data instead of a simple JSON file or database
- **Pros**: Type-safe, queryable, relationship support, built-in sync capabilities
- **Tradeoffs**: More complex setup, larger footprint
- **Why**: Scales better for future features (recurring tasks, categories, cloud sync)

### 2. **Singleton Pattern for ThemeManager**
**Decision**: Implemented ThemeManager as a singleton
- **Pros**: Single instance ensures consistency, easy access from any view
- **Tradeoffs**: Tight coupling, harder to unit test (mitigated with dependency injection for tests)
- **Why**: Theme should be app-wide singleton - only one active theme at any time

### 3. **End-of-Day Expiration (23:59:59)**
**Decision**: Tasks expire at 23:59:59 instead of a specific time
- **Pros**: Intuitive for daily task app, matches "end of day" concept
- **Tradeoffs**: Can't set custom expiration times (UI allows it, but default is EOD)
- **Why**: Simpler UX for daily todo app - most users think in terms of "today"

### 4. **@MainActor for TodoViewModel**
**Decision**: Used `@MainActor` annotation for thread safety
- **Pros**: Compiler enforces main thread execution, prevents data races
- **Tradeoffs**: Can't use async/await for Core Data operations from init
- **Why**: iOS 16+ standard for UI state management

### 5. **In-Memory Core Data for Testing**
**Decision**: Created in-memory contexts for unit tests
- **Pros**: Tests don't affect real database, fast execution, isolation
- **Tradeoffs**: Complex setup code, doesn't test actual database save/load
- **Why**: Reliable, fast, isolated tests without side effects

### 6. **Light/Dark Mode with Static Colors**
**Decision**: Hardcoded light (0.3 opacity) and dark (0.7 opacity) gray secondary colors
- **Pros**: Simple, predictable, perceptually consistent
- **Tradeoffs**: Not as dynamic as system appearance-based theming
- **Why**: Gives app more visual identity while maintaining readability

### 7. **iOS 16 Compatible (No iOS 17+ Features)**
**Decision**: Avoided `onChange(of:)` modifier, used `onDisappear` instead
- **Pros**: Broader device support, iOS 16+ covers ~95% of users
- **Tradeoffs**: Missing some newer iOS 17 conveniences
- **Why**: Hackathon app needs wide compatibility

---

## 🚀 What Would I Improve With More Time

### Short Term (1-2 hours)
1. **Remove Debug Logging**
   - Clean up print statements in TodoViewModel
   - Add proper logging framework (OSLog)

2. **UI Polish**
   - Add smooth animations when tasks are added/deleted
   - Implement swipe-to-delete gesture
   - Add pull-to-refresh functionality

3. **Enhanced Error Handling**
   - User-facing error messages (toasts/alerts)
   - Graceful Core Data failure recovery
   - Network error handling (for future sync)

4. **Custom Expiration Times**
   - Improve UI to allow custom expiration times per task
   - Show more time options (12PM, 6PM, EOD, etc.)

### Medium Term (4-8 hours)
5. **Task Categories/Tags**
   - Add categorization system
   - Filter tasks by category
   - Color-code by category

6. **Recurring Tasks**
   - Daily, weekly, monthly recurrence
   - Smart list showing recurring vs one-time tasks

7. **Search & Filter**
   - Search by task title/description
   - Filter by completion status, expiration time
   - Sort by multiple criteria

8. **Notifications**
   - Push notifications before task expiration
   - Configurable reminder times
   - Sound options

9. **CloudKit Sync**
   - iCloud backup and sync
   - Multi-device support
   - Conflict resolution

### Long Term (8+ hours)
10. **Advanced Features**
    - Widgets (Lock Screen, Home Screen)
    - Siri shortcuts integration
    - Apple Watch app
    - Collaborative tasks (share with others)

11. **Performance Optimization**
    - Lazy loading for large task lists
    - Image caching for app icons
    - Battery optimization for background refresh

12. **Analytics & Insights**
    - Task completion trends
    - Productivity insights
    - Streaks/achievements
    - Export data as CSV/PDF

13. **Accessibility**
    - VoiceOver support optimization
    - Dynamic Type support
    - High contrast mode
    - Keyboard navigation

14. **Testing Coverage**
    - UI tests for SwiftUI views
    - Performance tests
    - Integration tests for Core Data sync
    - Snapshot testing for UI regression

### Architecture Improvements
15. **Dependency Injection**
    - Make DateUtils injectable
    - Better testability without singletons
    - Configuration per environment

16. **Repository Pattern**
    - Decouple Core Data from ViewModel
    - Easier to swap persistence layer
    - Mock repository for testing

17. **Combine/Reactive Streams**
    - Combine operators for complex flows
    - Better error handling chains
    - Reusable reactive components

---

## 📊 Testing

The project includes comprehensive unit tests covering:

- **TaskTests**: Task creation, completion, expiration logic
- **DateUtilsTests**: Date calculations and formatting
- **ThemeColorTests**: Theme color system
- **ThemeManagerTests**: Theme persistence and switching
- **TodoViewModelTests**: Task CRUD operations, statistics
- **TodoTaskIntegrationTests**: End-to-end Core Data operations

Run tests with: **Cmd + U** in Xcode

---

## 🔧 Technical Stack

- **Language**: Swift 5.9+
- **Framework**: SwiftUI
- **Minimum iOS**: 16.0
- **Architecture**: MVVM
- **Storage**: Core Data
- **UI Components**: Native SwiftUI
- **State Management**: @Published, @StateObject
- **Testing**: XCTest

---

## 📝 Project Structure

```
Todo_hackathon/
├── Models/
│   └── TodoTask.swift           # Core Data entity
├── ViewModels/
│   └── TodoViewModel.swift      # Business logic
├── Views/
│   ├── ContentView.swift        # Main screen
│   ├── TaskRowView.swift        # Task item component
│   ├── AddTaskView.swift        # Add task form
│   └── ThemeSettingsView.swift  # Theme settings
├── Utils/
│   ├── ThemeManager.swift       # Theme & color management
│   ├── DateUtils.swift          # Date utilities
│   ├── HapticManager.swift      # Haptic feedback
│   ├── NotificationManager.swift # Notifications
│   └── Others...
└── Todo_hackathonApp.swift      # App entry point
```

---

## 🎓 Lessons Learned

1. **Timezone Awareness**: Tasks were expiring early due to timezone UTC conversion - learned to be explicit about date components
2. **iOS 16 Compatibility**: Had to avoid iOS 17+ features - using `onDisappear` instead of `onChange`
3. **Core Data Context Management**: Importance of refreshing context and proper save/fetch cycles
4. **Testing In-Memory Databases**: In-memory contexts significantly speed up tests
5. **Singleton Pattern Limitations**: Good for themes but creates tight coupling - DI would be better

---

## 📄 License

MIT - Feel free to use this project for learning and experimentation.

---

## 👤 Author
Sagar Mahindrakar
Built for Todo Hackathon - February 2026

---

## 🤝 Contributing

This is a hackathon project. Fork it and build upon it!

---

**Last Updated**: February 17, 2026
**Status**: ✅ Fully Functional for iOS 16+
