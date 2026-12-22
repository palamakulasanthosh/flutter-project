# Mini Chat

A lightweight Flutter chat UI prototype featuring a Material 3 dark theme, directional message bubbles, live message sending with auto-scroll, and per-message English ↔ Telugu translation toggles.

## Features

- **Material 3 Dark Theme**: Seeded from `#38BDF8` with dark slate surfaces (`#0B1120`, `#0F172A`, `#1E293B`).
- **Directional Chat Bubbles**: Aligns `Sender.me` messages to the right (`primaryContainer`) and `Sender.other` messages to the left with asymmetric corner radii and timestamps.
- **Per-Message Translation Toggle**: Messages with non-empty `teluguText` display a **Translate / Show English** chip (`_TranslateChip`) to switch between `englishText` and `teluguText`.
- **Live Composer & Auto-Scroll**: Trims whitespace, rejects empty sends, appends messages with a 12-hour formatted `TimeOfDay` timestamp, clears the input, and smoothly scrolls to the bottom after frame layout.
- **Pre-Seeded Conversation**: Ships with 5 sample messages (`kInitialMessages`) covering a standup and API contract discussion.

## Project Structure

Everything currently lives in a single Dart file (e.g., `lib/main.dart`):

| Symbol | Role |
| --- | --- |
| `MiniChatApp` | Root `MaterialApp` configured for `ThemeMode.dark` and Material 3. |
| `Sender` | Enum distinguishing `other` and `me`. |
| `ChatMessage` | Model holding ID, sender, English/Telugu text, timestamp, `showTelugu` flag, `canTranslate`, and `activeText`. |
| `kInitialMessages` | Seeded list of 5 sample `ChatMessage` entries. |
| `ChatScreen` / `_ChatScreenState` | Owns message state, text/scroll controllers, sending, translation toggling, and time formatting. |
| `MessageList` | `ListView.builder` rendering the message list. |
| `MessageBubble` | Renders an individual bubble, optional `_TranslateChip`, and timestamp. |
| `MessageComposer` | Bottom input bar with `TextField` (`TextInputAction.send`) and filled send `IconButton`. |

## Getting Started

### Prerequisites

- Flutter SDK (Dart 3+ / Material 3 support; uses `super.key` and `MediaQuery.sizeOf`).

### Run

1. Place the code in `lib/main.dart` of a Flutter project.
2. Fetch packages and run:

```bash
flutter pub get
flutter run
