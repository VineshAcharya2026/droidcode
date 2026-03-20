# DroidCode 🖥️

A VS Code-like code editor for Android, built with Flutter + Monaco Editor.

## Architecture

```
DroidCode
├── Flutter Shell          → Native Android UI (Activity Bar, Sidebar, Status Bar)
├── Monaco WebView         → The actual code editor (same engine as VS Code)
├── File System Service    → Read/write files via Android Storage
├── Tab Manager            → Riverpod state for open files
└── Command Palette        → Searchable command interface
```

## Quick Start

### Prerequisites
- Flutter SDK 3.16+
- Android Studio / VS Code
- Android device or emulator (API 26+, recommended API 33+)
- 4GB+ RAM device for best performance

### Setup

```bash
# 1. Clone and enter project
cd droidcode

# 2. Install dependencies
flutter pub get

# 3. Add fonts (JetBrains Mono)
#    Download from https://www.jetbrains.com/legalnotice/licenses/jetbrainsmono/
#    Place in assets/fonts/:
#      - JetBrainsMono-Regular.ttf
#      - JetBrainsMono-Bold.ttf
#      - JetBrainsMono-Italic.ttf

# 4. Run on Android
flutter run

# 5. Build release APK
flutter build apk --release --split-per-abi
```

### Monaco Editor (Production)

For production, replace the CDN Monaco with a local bundle:

```bash
# In assets/monaco/, download monaco-editor
npm install monaco-editor
cp -r node_modules/monaco-editor/min assets/monaco/
```

Then update `assets/monaco/editor.html` to use local paths:
```javascript
require.config({ paths: { vs: 'monaco-editor/min/vs' } });
```

## Project Structure

```
lib/
├── main.dart                     # App entry point
├── core/
│   ├── editor/
│   │   ├── monaco_bridge.dart    # WebView ↔ Flutter comms
│   │   └── tab_manager.dart      # Open file tabs state
│   └── fs/
│       └── file_system.dart      # File I/O + project management
└── ui/
    ├── shell/
    │   ├── app_shell.dart         # Main layout (activity bar + sidebar + editor)
    │   ├── activity_bar.dart      # Left icon strip
    │   ├── sidebar.dart           # Explorer / Search / Git panels
    │   ├── editor_area.dart       # Monaco WebView + tab bar
    │   ├── panel.dart             # Terminal / Output / Problems
    │   └── status_bar.dart        # Bottom info bar
    ├── explorer/
    │   └── file_tree.dart         # Recursive file tree widget
    ├── widgets/
    │   └── command_palette.dart   # Ctrl+Shift+P command palette
    └── theme/
        └── app_theme.dart         # VS Code dark theme colors

assets/
├── monaco/
│   └── editor.html               # Monaco editor with custom theme + JS bridge
└── xterm/                        # (Phase 3) xterm.js for terminal
```

## Roadmap

| Phase | Features | Status |
|-------|----------|--------|
| **Phase 1** ✅ | Monaco editor + File open/save + Tabs | **This PR** |
| **Phase 2** | Search in files, themes, settings UI | Planned |
| **Phase 3** | Terminal (flutter_pty + xterm.js) | Planned |
| **Phase 4** | LSP (JS/TS, Python, Dart autocomplete) | Planned |
| **Phase 5** | Command palette polish, keybindings | Planned |
| **Phase 6** | Git UI, extension system | Planned |

## Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| `Ctrl+S` | Save file |
| `Ctrl+Shift+P` | Command Palette |
| `Ctrl+B` | Toggle Sidebar |
| `Ctrl+`` ` | Toggle Terminal |
| `Ctrl+Tab` | Next Tab |
| `Ctrl+F` | Find |
| `Ctrl+G` | Go to Line |

## Contributing

Each phase is a separate feature branch. Start with:
```bash
git checkout -b phase-2/search-and-themes
```

## License

MIT
