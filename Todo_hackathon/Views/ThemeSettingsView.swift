import SwiftUI

struct ThemeSettingsView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                Section(header: Text("App Mode")) {
                    VStack(spacing: 16) {
                        ForEach(AppColorScheme.allCases, id: \.self) { scheme in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(scheme.displayName)
                                        .font(.headline)
                                    
                                    Text(scheme == .light ? "Light background" : "Dark background")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                if themeManager.currentColorScheme == scheme {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.title3)
                                        .foregroundColor(themeManager.currentTheme.color)
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                withAnimation(.easeInOut) {
                                    themeManager.currentColorScheme = scheme
                                }
                                HapticManager.shared.mediumTap()
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                Section(header: Text("Color Theme")) {
                    VStack(spacing: 16) {
                        ForEach(ThemeColor.allCases, id: \.self) { color in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(color.displayName)
                                        .font(.headline)
                                    
                                    HStack(spacing: 8) {
                                        ForEach(0..<5, id: \.self) { _ in
                                            Circle()
                                                .fill(color.color)
                                                .frame(width: 12, height: 12)
                                        }
                                    }
                                }
                                
                                Spacer()
                                
                                if themeManager.currentTheme == color {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.title3)
                                        .foregroundColor(color.color)
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                withAnimation(.easeInOut) {
                                    themeManager.currentTheme = color
                                }
                                HapticManager.shared.mediumTap()
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                Section(header: Text("Preview")) {
                    Button(action: {
                        HapticManager.shared.success()
                    }) {
                        HStack {
                            Text("Test Success Haptic")
                            Spacer()
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(themeManager.currentTheme.color)
                        }
                    }
                    
                    Button(action: {
                        HapticManager.shared.lightTap()
                    }) {
                        HStack {
                            Text("Test Light Haptic")
                            Spacer()
                            Image(systemName: "hand.tap")
                                .foregroundColor(themeManager.currentTheme.color)
                        }
                    }
                }
            }
            .navigationTitle("Theme Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    ThemeSettingsView()
        .environmentObject(ThemeManager.shared)
}
