# Changelog

All notable changes to the Weekly app will be documented in this file.

## [1.0.0] - 2025-11-23

### Added
- Initial release of Weekly app
- Onboarding flow with daily focus time goal setting
- Daily log recording with focus time, mood, and notes
- Weekly overview with statistics and day-by-day breakdown
- AI-powered weekly summary generation (Mock implementation)
- Weekly review screen with expandable sections
- Settings screen with goal adjustment and data management
- Local data persistence using sqflite
- Material 3 design with dark mode support
- Navigation using GoRouter
- State management with Riverpod

### Features
- **Daily Logging**: Record focus time (hours + minutes), mood (high/ok/low), work summary, and additional notes
- **Weekly Overview**: View current week with total focus time and days meeting goal
- **AI Weekly Summary**: Generate comprehensive weekly reviews including:
  - Overall summary
  - Highlights and wins
  - Struggles and obstacles
  - Next week recommendations
- **Settings**: Adjust minimum daily focus time goal (0.5 - 8 hours)
- **Data Management**: Clear all data option with confirmation dialog

### Technical
- Clean architecture with separate layers for models, services, providers, and screens
- Type-safe routing with GoRouter
- Reactive state management with Riverpod
- Robust date/week handling utilities
- Abstract AI service interface for easy integration
- Comprehensive error handling

### Mock AI Service
- Statistical analysis of weekly data
- Generates summaries based on:
  - Total focus time and average per day
  - Days meeting goal vs. days below goal
  - Mood distribution
  - Work summaries from daily logs

## [Unreleased]

### Planned
- Integration with real AI services (OpenAI, Claude, Gemini)
- Data export (JSON, CSV)
- Multi-week comparison view
- Reminder notifications
- Custom theme colors
- Cloud backup and sync
- Statistics charts and visualizations
- Multi-language support (English)
- iPad-optimized layouts
