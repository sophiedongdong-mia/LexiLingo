import SwiftUI

struct LanguageSettingsView: View {
    @Environment(LanguageSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss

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

                    // Show recommendation
                    let recommended = settings.recommendedDictionary
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundStyle(.yellow)
                            .font(.caption)
                        Text("Recommended: **\(recommended.rawValue)**")
                            .font(.caption)
                        Spacer()
                        if settings.preferredDictionary != recommended {
                            Button("Use") {
                                settings.preferredDictionary = recommended
                            }
                            .font(.caption)
                        }
                    }

                    Text(settings.preferredDictionary.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } header: {
                    Text("Dictionary for Word Details")
                }

                Section {
                    HStack {
                        Text("Current pair")
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(settings.languagePairLabel)
                    }
                }
            }
            .navigationTitle("Language Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
