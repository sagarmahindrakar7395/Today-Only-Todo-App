import SwiftUI
import Combine

enum AppColorScheme: String, CaseIterable, Codable {
    case light = "light"
    case dark = "dark"
    
    var displayName: String {
        self.rawValue.prefix(1).uppercased() + self.rawValue.dropFirst()
    }
}

enum ThemeColor: String, CaseIterable, Codable {
    case blue = "blue"
    case purple = "purple"
    case pink = "pink"
    case green = "green"
    case orange = "orange"
    case red = "red"
    case teal = "teal"
    
    var color: Color {
        switch self {
        case .blue:
            return .blue
        case .purple:
            return .purple
        case .pink:
            return .pink
        case .green:
            return .green
        case .orange:
            return .orange
        case .red:
            return .red
        case .teal:
            return .teal
        }
    }
    
    var displayName: String {
        self.rawValue.prefix(1).uppercased() + self.rawValue.dropFirst()
    }
}

class ThemeManager: ObservableObject {
    @Published var currentTheme: ThemeColor {
        didSet {
            UserDefaults.standard.set(currentTheme.rawValue, forKey: "selectedTheme")
        }
    }
    
    @Published var currentColorScheme: AppColorScheme {
        didSet {
            UserDefaults.standard.set(currentColorScheme.rawValue, forKey: "selectedColorScheme")
        }
    }
    
    static let shared = ThemeManager()
    
    private init() {
        let saved = UserDefaults.standard.string(forKey: "selectedTheme") ?? "blue"
        self.currentTheme = ThemeColor(rawValue: saved) ?? .blue
        
        let savedScheme = UserDefaults.standard.string(forKey: "selectedColorScheme") ?? "light"
        self.currentColorScheme = AppColorScheme(rawValue: savedScheme) ?? .light
    }
    
    func getSecondaryColor() -> Color {
        switch currentColorScheme {
        case .light:
            return .gray.opacity(0)
        case .dark:
            return .gray.opacity(0.9)
        }
    }
    
    func getSecondaryColorForHeader() -> Color {
        switch currentColorScheme {
        case .light:
            return .gray.opacity(0)
        case .dark:
            return .gray.opacity(0.2)
        }
    }
    
    func getBackgroundColor() -> Color {
        switch currentColorScheme {
        case .light:
            return .white
        case .dark:
            return .black
        }
    }
}
