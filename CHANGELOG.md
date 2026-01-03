# Changelog

All notable changes to this project will be documented in this file.

## [1.0.0+1] - 2026-01-03

### Added
- **Exact Scheduling**: Integrated `AndroidAlarmManager` for precise campaign delivery.
- **Direct Send**: Ability to manually input phone numbers in Composer.
- **Modern Dashboard**: Complete UI overhaul with quick actions and stats overview.
- **Search Debounce**: Optimized contact search for large lists (400ms delay).
- **Dark Mode**: Initial support for system-based dark theme.

### Fixed
- **Release Build Crash**: Fixed `contact_repository` syntax error.
- **Background Tasks**: Resolved `Workmanager` reliability issues by migrating to AlarmManager.
- **Navigation**: Fixed broken links on Dashboard cards.

### Changed
- **Performance**: Moved contact sorting to Dart isolate for better performance.
