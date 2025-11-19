# Bazel iOS App Demo

This project demonstrates a multi-module iOS application built using [Bazel](https://bazel.build/). It showcases how to manage dependencies with Swift Package Manager (via `rules_swift_package_manager`) and integrate with Xcode using `rules_xcodeproj`.

## Features

- **Bazel Build System**: Fast, reproducible, and incremental builds.
- **SwiftPM Integration**: External dependencies (e.g., Alamofire) managed via `Package.swift`.
- **Modular Architecture**: Codebase split into `Core`, `Features`, and `App` modules.
- **Xcode Generation**: Generate a fully functional Xcode project for development.

## Prerequisites

- **Bazel**: Install via [Bazelisk](https://github.com/bazelbuild/bazelisk) (recommended).
  ```bash
  brew install bazelisk
  ```
- **Xcode**: Xcode 15 or later.
- **Swift**: Swift 5.9 or later.

## Getting Started

A `Makefile` is provided for convenience.

### 1. Build the App
Build the application target using Bazel:
```bash
make build
```

### 2. Run in Simulator
Launch the app in the iOS Simulator:
```bash
make run
```

### 3. Generate Xcode Project
Generate an Xcode project (`bazeltry.xcodeproj`) to use Xcode features like autocomplete and debugging:
```bash
make project
```
Open the generated project:
```bash
open bazeltry.xcodeproj
```

### 4. Clean
Clean build artifacts:
```bash
make clean
```

## Project Structure

```
.
├── MODULE.bazel        # Bazel module definition and dependencies
├── BUILD.bazel         # Root build file (Xcode project generation)
├── Package.swift       # SwiftPM dependencies
├── Makefile            # Convenience commands
├── App/                # Main application target
├── Core/
│   └── Networking/     # Networking module (wraps Alamofire)
└── Features/
    └── PostList/       # Feature module (UI and Logic)
```

## Architecture

The app follows a modular architecture to enforce separation of concerns and improve build times.

- **Core/Networking**: A low-level module that handles network requests. It encapsulates external dependencies like Alamofire.
- **Features/PostList**: A feature module containing the UI and business logic for displaying posts. It depends on `Core/Networking`.
- **App**: The main entry point that assembles the features and configures the application.
