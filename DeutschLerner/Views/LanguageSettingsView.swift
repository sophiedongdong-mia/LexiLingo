import SwiftUI
import UserNotifications

struct LanguageSettingsView: View {
    @Environment(LanguageSettings.self) private var settings
    @Environment(StoreManager.self) private var storeManager
    @Environment(\.dismiss) private var dismiss
    @State private var notificationStatus: UNAuthorizationStatus?
    @State private var showPermissionDeniedAlert = false
    @State private var showUpgrade = false

    var body: some View {
        @Bindable var settings = settings
        NavigationStack {
            Form {
                Section("Source Language (text you paste)") {
                    Picker("From", selection: $settings.sourceLanguage) {
                        ForEach(SupportedLanguage.allCases) { lang in
                            Text("\(lang.flag) \(lang.displayName)")
                                .tag(lang)
                        }
                    }
                    .pickerStyle(.navigationLink)
                }

                Section("Target Language (translation)") {
                    Picker("To", selection: $settings.targetLanguage) {
                        ForEach(SupportedLanguage.allCases) { lang in
                            Text("\(lang.flag) \(lang.displayName)")
                                .tag(lang)
                        }
                    }
                    .pickerStyle(.navigationLink)
                }

                Section {
                    Picker("Dictionary", selection: $settings.preferredDictionary) {
                        ForEach(DictionarySource.allCases) { dict in
                            VStack(alignment: .leading) {
                                Text(dict.rawValue)
                            }
                            .tag(dict)
                        }
                    }
                    .pickerStyle(.navigationLink)

                    let recommended = settings.recommendedDictionary
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundStyle(Theme.warning)
                            .font(.caption)
                        Text("Recommended: **\(recommended.rawValue)**")
                            .font(.caption)
                        Spacer()
                        if settings.preferredDictionary != recommended {
                            Button("Use") {
                                settings.preferredDictionary = recommended
                            }
                            .font(.caption)
                            .foregroundStyle(Theme.accent)
                        }
                    }

                    Text(settings.preferredDictionary.description)
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                } header: {
                    Text("Dictionary for Word Details")
                }

                Section {
                    HStack {
                        Text("Current pair")
                            .foregroundStyle(Theme.textSecondary)
                        Spacer()
                        Text(settings.languagePairLabel)
                            .foregroundStyle(Theme.textPrimary)
                    }
                }

                // Upgrade to Pro
                if !storeManager.isPro {
                    Section {
                        Button {
                            showUpgrade = true
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "crown.fill")
                                    .font(.title2)
                                    .foregroundStyle(Theme.warning)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Upgrade to Pro")
                                        .font(.headline)
                                        .foregroundStyle(Theme.textPrimary)
                                    Text("Unlock all features")
                                        .font(.caption)
                                        .foregroundStyle(Theme.textSecondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(Theme.textTertiary)
                            }
                            .padding(.vertical, 4)
                        }
                        .buttonStyle(.plain)
                    }
                }

                // Appearance
                Section("Appearance") {
                    if storeManager.isPro {
                        Picker("Theme", selection: $settings.selectedTheme) {
                            ForEach(AppTheme.allCases) { theme in
                                HStack(spacing: 8) {
                                    ThemeSwatch(theme: theme)
                                    Text(theme.rawValue)
                                }
                                .tag(theme)
                            }
                        }
                        .pickerStyle(.navigationLink)

                        HStack(spacing: 12) {
                            ForEach(AppTheme.allCases) { theme in
                                Button {
                                    settings.selectedTheme = theme
                                } label: {
                                    VStack(spacing: 6) {
                                        ThemePreview(theme: theme)
                                        Text(theme.rawValue)
                                            .font(.caption.weight(.medium))
                                            .foregroundStyle(settings.selectedTheme == theme ? Theme.accent : Theme.textSecondary)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    } else {
                        HStack(spacing: 12) {
                            VStack(spacing: 6) {
                                ThemePreview(theme: .purple)
                                Text("Purple")
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(Theme.accent)
                            }
                            VStack(spacing: 6) {
                                ZStack {
                                    ThemePreview(theme: .ivory)
                                    Image(systemName: "lock.fill")
                                        .foregroundStyle(Theme.textTertiary)
                                }
                                Text("Ivory")
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(Theme.textTertiary)
                            }
                            .onTapGesture { showUpgrade = true }
                        }
                        .padding(.vertical, 4)
                    }
                }

                // Reminders
                Section {
                    if storeManager.isPro {
                        Toggle("Enable Reminders", isOn: $settings.remindersEnabled)
                        .tint(Theme.accent)
                        .onChange(of: settings.remindersEnabled) { _, enabled in
                            if enabled {
                                Task {
                                    let granted = await NotificationManager.shared.requestPermission()
                                    notificationStatus = await NotificationManager.shared.checkPermissionStatus()
                                    if !granted {
                                        settings.remindersEnabled = false
                                        showPermissionDeniedAlert = true
                                    } else {
                                        NotificationManager.shared.scheduleReminders(
                                            enabled: true,
                                            time: settings.reminderTime,
                                            frequency: settings.reminderFrequency
                                        )
                                    }
                                }
                            } else {
                                NotificationManager.shared.scheduleReminders(
                                    enabled: false,
                                    time: settings.reminderTime,
                                    frequency: settings.reminderFrequency
                                )
                            }
                        }

                    if settings.remindersEnabled {
                        DatePicker("Time", selection: $settings.reminderTime, displayedComponents: .hourAndMinute)
                            .onChange(of: settings.reminderTime) {
                                NotificationManager.shared.scheduleReminders(
                                    enabled: settings.remindersEnabled,
                                    time: settings.reminderTime,
                                    frequency: settings.reminderFrequency
                                )
                            }

                        Picker("Frequency", selection: $settings.reminderFrequency) {
                            ForEach(ReminderFrequency.allCases) { freq in
                                Text(freq.rawValue).tag(freq)
                            }
                        }
                        .pickerStyle(.navigationLink)
                        .onChange(of: settings.reminderFrequency) {
                            NotificationManager.shared.scheduleReminders(
                                enabled: settings.remindersEnabled,
                                time: settings.reminderTime,
                                frequency: settings.reminderFrequency
                            )
                        }

                        if notificationStatus == .denied {
                            HStack(spacing: 4) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundStyle(Theme.warning)
                                    .font(.caption)
                                Text("Notifications disabled in system Settings")
                                    .font(.caption)
                                    .foregroundStyle(Theme.warning)
                            }
                        }
                    }
                    } else {
                        Button {
                            showUpgrade = true
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "lock.fill")
                                    .foregroundStyle(Theme.textTertiary)
                                Text("Reminders are a Pro feature")
                                    .font(.callout)
                                    .foregroundStyle(Theme.textSecondary)
                            }
                        }
                    }
                } header: {
                    Text("Flashcard Reminders")
                }

                // Feedback
                Section("Feedback & Support") {
                    Button {
                        let subject = "VocabLens Feedback"
                            .addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                        let body = "\n\n---\nApp Version: 1.1.1\nTheme: \(settings.selectedTheme.rawValue)"
                            .addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                        if let url = URL(string: "mailto:jundong.app@gmail.com?subject=\(subject)&body=\(body)") {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("Send Feedback", systemImage: "envelope")
                            .foregroundStyle(Theme.textPrimary)
                    }

                    Button {
                        let subject = "VocabLens Bug Report"
                            .addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                        let body = "Please describe the bug:\n\n\nSteps to reproduce:\n1. \n2. \n3. \n\n---\nApp Version: 1.1.1\nTheme: \(settings.selectedTheme.rawValue)"
                            .addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                        if let url = URL(string: "mailto:jundong.app@gmail.com?subject=\(subject)&body=\(body)") {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("Report a Bug", systemImage: "ladybug")
                            .foregroundStyle(Theme.textPrimary)
                    }

                    HStack {
                        Text("Version")
                            .foregroundStyle(Theme.textSecondary)
                        Spacer()
                        Text("1.1.1")
                            .foregroundStyle(Theme.textTertiary)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bg)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Theme.accent)
                }
            }
            .task {
                notificationStatus = await NotificationManager.shared.checkPermissionStatus()
            }
            .alert("Notifications Disabled", isPresented: $showPermissionDeniedAlert) {
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Please enable notifications in Settings to receive flashcard reminders.")
            }
            .sheet(isPresented: $showUpgrade) {
                UpgradePromptView()
                    .presentationDetents([.large])
            }
        }
    }
}

/// Small color swatch showing theme colors
private struct ThemeSwatch: View {
    let theme: AppTheme

    var body: some View {
        HStack(spacing: 2) {
            Circle().fill(bgColor).frame(width: 12, height: 12)
            Circle().fill(accentColor).frame(width: 12, height: 12)
        }
    }

    private var bgColor: Color {
        switch theme {
        case .purple: Color(hex: 0x1E1E2E)
        case .ivory: Color(hex: 0xFAF8F5)
        }
    }

    private var accentColor: Color {
        switch theme {
        case .purple: Color(hex: 0x8B5CF6)
        case .ivory: Color(hex: 0x7C3AED)
        }
    }
}

/// Mini preview card for theme selection
private struct ThemePreview: View {
    let theme: AppTheme

    var body: some View {
        VStack(spacing: 3) {
            RoundedRectangle(cornerRadius: 2)
                .fill(textColor)
                .frame(width: 40, height: 4)
            RoundedRectangle(cornerRadius: 2)
                .fill(textColor.opacity(0.5))
                .frame(width: 30, height: 3)
            RoundedRectangle(cornerRadius: 3)
                .fill(accentColor)
                .frame(width: 36, height: 8)
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .background(bgColor)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(borderColor, lineWidth: 1.5)
        )
    }

    private var bgColor: Color {
        switch theme {
        case .purple: Color(hex: 0x1E1E2E)
        case .ivory: Color(hex: 0xFAF8F5)
        }
    }
    private var textColor: Color {
        switch theme {
        case .purple: Color(hex: 0xE2E2F0)
        case .ivory: Color(hex: 0x1A1A2E)
        }
    }
    private var accentColor: Color {
        switch theme {
        case .purple: Color(hex: 0x8B5CF6)
        case .ivory: Color(hex: 0x7C3AED)
        }
    }
    private var borderColor: Color {
        switch theme {
        case .purple: Color(hex: 0x3E3E56)
        case .ivory: Color(hex: 0xD1CFC9)
        }
    }
}
