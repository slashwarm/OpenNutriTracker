# Getting Started

For setup first you need the following things:

- Flutter Version 3.27.1
- IDE like Android Studio or VS Code with Flutter Plugin installed.

## API Setup

OpenNutriTracker uses several APIs for food detection and nutritional data.

### 1. Gemini AI (Food Detection)

Used for identifying food from images.

1. Get an API key from [Google AI Studio](https://aistudio.google.com/).
2. Add it to your `.env` as `GEMINI_API_KEY`.

### 2. USDA FoodData Central (Nutritional Data)

Used for food search and detailed nutritional information.

1. Register for an API key at [FDC Data API](https://fdc.nal.usda.gov/api-guide.html).
2. Add it to your `.env` as `FDC_API_KEY`.

## Steps to run App

1. Clone the repository with Git

`git clone https://github.com/simonoppowa/OpenNutriTracker.git`

2. Configure `.env`

Create a `.env` file in the root directory and add your API keys (see `.env.example`).

3. Get Dependencies

`flutter pub get`

4. Run Build Runner to generate Files

`flutter pub run build_runner build`

5. Run App

`flutter run lib/main.dart`

## Running the Application

The application can be run on multiple platforms. Here are the commands for each:

### Web (Chrome)

```bash
flutter run -d chrome
```

### iOS

```bash
open -a Simulator
flutter run
```

### macOS

```bash
flutter run -d macos
```

### Android

```bash
flutter run -d android
```
