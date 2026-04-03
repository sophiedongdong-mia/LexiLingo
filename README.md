# VocabLens

A powerful iOS language learning app built with SwiftUI, designed to help you learn German and other languages through reading, translating, and vocabulary building.

## Features

### Translate & Read
- Paste any text and get sentence-by-sentence translations powered by Apple's on-device Translation framework
- Tap any word to see its translation instantly
- Save words to your personal vocabulary with one tap
- Automatic article saving — every translation is preserved for later review

### Articles
- Browse all your translated texts in a searchable library
- Saved words are highlighted in the source text (purple) and their translations are highlighted in the target text (amber)
- Tap highlighted words to see their meaning inline
- Multi-select and bulk delete for easy management

### Word List
- Full vocabulary manager with search, sort, and filter
- **Sort by**: date added, alphabetical, or star rating
- **Filter by**: star rating (unrated, 1+ to 5), word type (nouns, verbs, other)
- Star rating system (1-5) to track your mastery of each word
- German nouns automatically display their article (der/die/das)
- Verb and noun forms are auto-detected with base form extraction
- Quiz mode hides translations for self-testing

### Flashcards
- Spaced repetition review with tap-to-flip cards
- Filter by time period (today, last 7 days, last 30 days, all)
- Filter by star rating to focus on words you find difficult
- Session summary with accuracy percentage
- Shuffle and restart for repeated practice

### Dictionary Lookup
- 8 integrated dictionary sources embedded in the app:
  - **dict.cc** — best for German-English
  - **LEO.org** — German pairs with grammar info and forums
  - **PONS** — European languages and Chinese
  - **Reverso** — contextual translations with example sentences
  - **Linguee** — parallel corpus with real-world usage
  - **Bab.la** — community dictionary with phrases
  - **WordReference** — Romance languages with English
  - **Wiktionary** — universal, community-driven
- Auto-recommends the best dictionary for your language pair
- Switch between sources with a single tap

### Reminders
- Configurable flashcard practice reminders
- Set your preferred time and frequency (daily, every 2-3 days, weekly)
- Local notifications — no account or internet required

### Appearance
- **Purple** theme — dark mode with purple accents
- **Ivory** theme — light, warm-white mode
- Switch themes instantly from Settings

### Supported Languages
German, English, Chinese, French, Spanish, Japanese, Korean, Italian, Portuguese, Russian, Arabic, Dutch, Polish, Turkish, Swedish

## Requirements
- iOS 18.0+
- iPhone or iPad

## Tech Stack
- SwiftUI + SwiftData
- Apple Translation Framework (on-device, offline capable)
- UserNotifications for reminders
- WebKit for dictionary integration

## Privacy
All data is stored locally on your device. No accounts, no cloud sync, no tracking. Translation is performed on-device using Apple's Translation framework.

## Version
1.1.1

## License
Copyright 2026. All rights reserved.
