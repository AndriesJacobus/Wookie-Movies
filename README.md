# Wookie Movies

A Flutter-based movie streaming dashboard for the Wookiee homeworld of Kashyyyk, specifically designed for the movie theater in Thikkiiana City. This application brings Earth's movies to Wookiee audiences.

## Project Overview

This application connects to the CodeSubmit Movie Database to provide Wookiee customers with a diverse selection of Earth movies, categorized by genre and featuring detailed information about each film.

## Architecture & Technical Decisions

The project follows a clean architecture approach with the following patterns and principles:

- **State Management**: Hybrid approach using both BLoC and Provider patterns
  - BLoC for complex business logic and state management
  - Provider for simpler state management and dependency injection

- **Component Structure**: Atomic Design pattern
  - Atoms: Basic UI components (buttons, inputs)
  - Molecules: Composite components (movie cards, search bars)
  - Organisms: Complex UI sections (movie grids, genre lists)
  - Templates: Screen layouts
  - Pages: Full screens with business logic

## Implementation Phases

### Phase 1: Core Setup and Basic Features ✓
- Project structure setup with atomic design principles
- Basic state management with Provider
- Movie model and service implementation
- Home screen with genre-based movie lists
- Movie detail screen
- Search functionality

### Phase 2: Enhanced State Management ✓
- Integration of BLoC pattern
- Separation of business logic from UI
- Implementation of event-driven architecture
- Enhanced error handling and loading states

### Phase 3: Advanced Features ✓
- Crawling text animation on detail screen (Star Wars style)
- Offline support with local caching
- Enhanced UI animations and transitions
- Unit and widget testing

### Phase 4: Polish and Testing ✓
- Performance optimization
- Comprehensive test coverage
- UI/UX refinements
- Documentation

## API Integration

The application connects to:
- Base URL: `https://wookie.codesubmit.io/movies`
- Search endpoint: `https://wookie.codesubmit.io/movies?q=<search_term>`
- Authentication: Bearer token authentication

## Getting Started

1. Clone the repository
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application:
   ```bash
   flutter run
   ```

## Testing

Run tests using:
```bash
flutter test
```

## Project Structure

```
lib/
├── core/               # Core functionality
│   ├── models/         # Base models
│   ├── services/       # Base services
│   └── utils/         # Utilities and helpers
├── features/          # Feature modules
│   └── movies/        # Movie feature
│       ├── models/    # Movie-related models
│       ├── providers/ # State management
│       ├── screens/   # UI screens
│       └── widgets/   # Reusable widgets
└── shared/           # Shared components
    └── widgets/      # Common widgets
```

---

Made with 💚 by [Andries Jacobus](github.com/andriesJacobus)