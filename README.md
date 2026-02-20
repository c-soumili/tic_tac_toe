<p align="center">
  <img src="assets/images/splash_icon.png" width="120" alt="TableOfT Logo"/>
</p>

<h1 align="center">TableOfT — Tic-Tac-Toe</h1>

<p align="center">
  <b>A real-time, multiplayer Tic-Tac-Toe game built with Flutter & Firebase</b><br/>
  Play against an <em>unbeatable Negamax AI</em> or challenge friends in real-time with invite codes and QR scanning.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.10%2B-02569B?logo=flutter&logoColor=white" alt="Flutter 3.10+"/>
  <img src="https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white" alt="Dart 3"/>
  <img src="https://img.shields.io/badge/Firebase-Firestore%20%7C%20Auth-FFCA28?logo=firebase&logoColor=black" alt="Firebase"/>
  <img src="https://img.shields.io/badge/License-Private-lightgrey" alt="License"/>
</p>

---

## ✨ Features

| Feature | Description |
|---|---|
| **🤖 AI Opponent (Negamax)** | Unbeatable AI powered by the Negamax algorithm with depth-sensitive scoring |
| **🎲 Random AI Mode** | Casual easy-mode with randomised moves for quick fun |
| **👥 Real-Time Multiplayer** | Play with friends over Firebase Firestore with live game-state synchronisation |
| **📱 QR Code Invites** | Generate & scan QR codes to join a friend's game lobby instantly |
| **🔗 Deep Link Sharing** | Share invite codes via any messaging app using `share_plus` |
| **🔐 Anonymous Auth** | Seamless sign-in — no email or password required (Firebase Anonymous Auth) |
| **📊 Player Statistics** | Persistent win / loss / draw tracking stored in Firestore |
| **💾 Local Persistence** | User session cached via `SharedPreferences` for instant re-launch |
| **🎨 Custom Theme** | Warm, playful colour palette with the *HappyMonkey* typeface |

---

## 🏗️ Architecture Overview

The codebase follows a **feature-first, layered architecture** that cleanly separates concerns across four top-level modules:

```
┌─────────────────────────────────────────────────┐
│                   Presentation                  │
│   features/  →  Screens, Widgets, Controllers   │
├─────────────────────────────────────────────────┤
│                    Core Layer                   │
│   core/  →  Models, Errors, Constants, Widgets  │
├─────────────────────────────────────────────────┤
│                    Data Layer                   │
│   data/  →  Repositories, Services              │
├─────────────────────────────────────────────────┤
│                   App Shell                     │
│   app/  →  Theme, Routes, Root Widget           │
└─────────────────────────────────────────────────┘
```

### Architectural Principles

- **Singleton Controllers** — `AuthController` and `GameController` use the factory-singleton pattern to maintain a single source of truth across the widget tree.
- **Repository Abstraction** — `GameRepository` and `UserRepository` define abstract interfaces; concrete implementations (`GameFirebaseRepository`, `UserFirestoreRepository`) can be swapped for testing or migration.
- **Sealed Result Types** — All asynchronous operations return `ResultStatus<T>` (`Success`, `FirebaseFailure`, `InternalFailure`), enabling exhaustive `switch` handling in the UI.
- **Centralised Error Mapping** — `ErrorMapper` translates raw Firebase exceptions and internal error codes into domain-specific `AppError` enums with user-friendly messages.

---

## 🔀 Application Data Flow

```mermaid
flowchart TD
    subgraph User["👤 User Interaction"]
        A["Launch App"]
    end

    subgraph Auth["🔐 Authentication Flow"]
        B["SplashScreen"]
        C{"User in\nLocalStorage?"}
        D["WelcomeScreen\n(Enter Username)"]
        E["Firebase Anonymous\nSign-In"]
        F["Save to\nSharedPreferences"]
        G["Create User Doc\nin Firestore"]
    end

    subgraph Home["🏠 Home"]
        H["HomeScreen\n(Hello, User!)"]
        I["Show Win Stats\n(StreamBuilder)"]
    end

    subgraph GameSetup["🎮 Game Setup"]
        J{"Play vs\nFriend?"}
        K["Create Game Doc\nin Firestore"]
        L["CreateGameScreen\n(QR + Invite Code)"]
        M["JoinGameScreen\n(Scan QR / Paste Code)"]
        N["Join Game Doc\nin Firestore"]
    end

    subgraph Gameplay["⚔️ Gameplay Loop"]
        O["GameScreen\n(StreamBuilder watches\nFirestore doc)"]
        P{"Whose\nTurn?"}
        Q["Human taps cell"]
        R["AiPlayer.placePawn\n(Negamax)"]
        S["Update board\nin Firestore"]
        T{"Game\nOver?"}
        U["EndAlert Dialog\n(Win / Loss / Draw)"]
        V["Update UserStats\nin Firestore"]
    end

    A --> B
    B --> C
    C -- "Yes" --> H
    C -- "No" --> D
    D --> E --> G --> F --> H
    H --> I
    H --> J
    J -- "Yes" --> K --> L
    L -- "Friend joins" --> O
    J -- "No (vs Phone)" --> K --> O
    J -- "Join" --> M --> N --> O
    O --> P
    P -- "Human" --> Q --> S
    P -- "AI / Phone" --> R --> S
    S --> T
    T -- "No" --> O
    T -- "Yes" --> U --> V --> H
```

---

## 🧠 AI Engine — Negamax Algorithm

The single-player AI is implemented in `features/ai/ai_player.dart` using the **Negamax** variant of Minimax — a zero-sum game tree search that treats both players symmetrically.

```mermaid
flowchart TB
    Start["placePawn(board)"] --> Iterate["For each empty cell"]
    Iterate --> Place["Place playerO"]
    Place --> Recurse["-negamax(board, \nplayerX, depth+1)"]
    Recurse --> Terminal{"Terminal\nState?"}
    Terminal -- "Winner found" --> Score["Return -(10 - depth)"]
    Terminal -- "Board full" --> Draw["Return 0"]
    Terminal -- "No" --> Deeper["Recurse deeper"]
    Deeper --> Recurse
    Score --> Best["Track best score"]
    Draw --> Best
    Best --> Iterate
    Best --> Return["Return best move index"]

    style Start fill:#0A9396,color:#fff
    style Return fill:#CA6702,color:#fff
```

**Key details:**

- **Depth-sensitive scoring** — wins closer to the root score higher (`10 - depth`), so the AI prefers the fastest path to victory.
- **Negation trick** — each recursive call negates the returned score, eliminating the need for separate `min` / `max` branches.
- **Win detection** — `EndGameTerms` uses a pre-computed `winMap` that maps each cell index to its contributing winning lines, enabling O(1) lookups per move.

---

## 📂 Project Structure

```
lib/
├── main.dart                          # Entry point: Firebase init → runApp
├── firebase_options.dart              # Auto-generated Firebase config
│
├── app/                               # ── App Shell ──
│   ├── app.dart                       # Root MaterialApp widget
│   ├── routes.dart                    # Centralised named-route generator
│   └── theme.dart                     # AppColorSwatch + AppTheme (HappyMonkey font)
│
├── core/                              # ── Shared Core Layer ──
│   ├── constants/
│   │   ├── error_codes.dart           # Internal error code strings
│   │   ├── image_constants.dart       # Asset path constants
│   │   └── text_constants.dart        # All user-facing strings
│   ├── errors/
│   │   ├── app_error.dart             # AppError enum + user-friendly messages
│   │   ├── error_mapper.dart          # Firebase → AppError translator
│   │   └── result.dart                # Sealed ResultStatus<T> (Success / Failure)
│   ├── models/
│   │   ├── cell_state.dart            # CellValue enum (empty, playerX, playerO)
│   │   ├── game_board_model.dart      # GameBoardModel + BoardStatus enum
│   │   ├── user_model.dart            # UserModel (uId, userName)
│   │   └── user_stats.dart            # UserStats (wins, losses, draws, totalPlays)
│   └── widgets/                       # Reusable UI components
│       ├── alert_button.dart
│       ├── cell.dart                  # Single board cell widget
│       ├── custom_snackbar.dart       # Success / error snackbar factory
│       ├── default_area.dart          # Safe-area + padding wrapper
│       ├── end_alert.dart             # Game-over overlay dialog
│       ├── fetch_data_loader.dart     # Loading animation (Lottie-style)
│       ├── field_header.dart          # Styled section label
│       ├── header_widget.dart         # Logo + title header
│       ├── info_text.dart             # Styled info / error text
│       ├── primary_button.dart        # Themed action button
│       ├── primary_textfield.dart     # Themed text input field
│       └── quit_alert.dart            # Quit confirmation dialog
│
├── data/                              # ── Data Layer ──
│   ├── repositories/
│   │   ├── game_repository.dart       # Abstract + Firebase game CRUD
│   │   └── user_repository.dart       # Abstract + Firebase user stats CRUD
│   └── services/
│       ├── auth_service.dart          # Abstract + Firebase anonymous auth
│       ├── deep_link_service.dart     # Game invite deep-link generator
│       └── local_storage_service.dart # SharedPreferences user cache
│
└── features/                          # ── Feature Modules ──
    ├── ai/
    │   └── ai_player.dart             # Negamax AI + EndGameTerms (win/draw logic)
    ├── auth/
    │   ├── auth_controller.dart       # Singleton: registration, stats, session
    │   └── screens/
    │       ├── splash_screen.dart      # Boot screen → auto-navigate
    │       ├── splash_widget.dart      # Splash logo + title
    │       └── welcome_screen.dart     # Username input + registration
    ├── game/
    │   ├── game_controller.dart       # Singleton: game lifecycle + scoring
    │   └── screens/
    │       ├── board_widget.dart       # 3×3 grid + move handlers
    │       ├── game_screen.dart        # Real-time game view (StreamBuilder)
    │       └── player_label.dart       # Player name + active-turn colour
    ├── home/
    │   └── screens/
    │       ├── home_screen.dart        # Main menu + stats stream
    │       └── new_game_sheet.dart     # Bottom sheet: Create / Join game
    └── lobby/
        └── screens/
            ├── create_game_screen.dart # Invite code + QR display + share
            ├── join_game_screen.dart   # Code input + QR scanner
            ├── qr_box.dart            # QR image container widget
            └── scan_qr_box.dart       # Camera scanner container widget
```

---

## 🔄 Real-Time Multiplayer Flow

```mermaid
sequenceDiagram
    participant P1 as Player X (Host)
    participant FS as Cloud Firestore
    participant P2 as Player O (Guest)

    P1->>FS: createGameVsFriend() → new doc in /games
    P1->>P1: Show invite code & QR
    P1-->>P2: Share code / QR via share_plus

    P2->>FS: joinGame(gameId) → read doc, set playerO, status=playing
    FS-->>P1: onSnapshot → GameScreen rebuilds
    FS-->>P2: onSnapshot → GameScreen rebuilds

    loop Each Turn
        alt Player X's turn
            P1->>FS: updateGame(board + currentTurn)
            FS-->>P2: onSnapshot → UI updates
        else Player O's turn
            P2->>FS: updateGame(board + currentTurn)
            FS-->>P1: onSnapshot → UI updates
        end
    end

    Note over P1,P2: EndGameTerms detects win/draw
    FS-->>P1: status=over, winner set
    FS-->>P2: status=over, winner set
    P1->>FS: updateUserStats()
    P2->>FS: updateUserStats()
```

---

## 🗄️ Firestore Data Schema

```mermaid
erDiagram
    USERS {
        string uId PK
    }
    USER_STATS {
        int wins
        int losses
        int draws
        int totalPlays
    }
    GAMES {
        string docId PK
        list board "List of 9 CellValue indices"
        bool isPhone
        map playerX "UserModel JSON"
        map playerO "UserModel JSON (nullable)"
        map currentTurn "UserModel JSON (nullable)"
        int status "BoardStatus enum index"
        map winner "UserModel JSON (nullable)"
        string createdAt "ISO 8601 timestamp"
    }

    USERS ||--o{ USER_STATS : "/{uId}/{userName}/stats"
    USERS ||--o{ GAMES : "creates / joins"
```

**Collection paths:**

| Collection | Document | Subcollection | Description |
|---|---|---|---|
| `users` | `{uId}` | `{userName}/stats` | Per-user win/loss/draw statistics |
| `games` | `{auto-id}` | — | Game board state, synced in real-time |

---

## 🛡️ Error Handling Pipeline

```mermaid
flowchart LR
    A["Firebase / Network\nException"] --> B["ErrorMapper"]
    B --> C["AppError Enum"]
    C --> D["ResultStatus\n(Failure subtype)"]
    D --> E["UI switch(result)\nSnackbar / InfoText"]

    style A fill:#C5221F,color:#fff
    style C fill:#CA6702,color:#fff
    style E fill:#0A9396,color:#fff
```

The error pipeline ensures **no raw exceptions leak to the UI**:

1. `ErrorMapper.mapFirebaseAuthError()` / `mapFirebaseError()` / `mapInternalError()` translate exceptions into `AppError` values.
2. Errors are wrapped in `FirebaseFailure` or `InternalFailure` (both extend `Failure<T>`).
3. UI layers pattern-match on the sealed `ResultStatus<T>` class to decide what to display.

---

## 🛠️ Tech Stack

| Layer | Technology | Purpose |
|---|---|---|
| **Framework** | Flutter 3.10+ / Dart 3 | Cross-platform UI |
| **Auth** | `firebase_auth` (Anonymous) | Zero-friction sign-in |
| **Database** | `cloud_firestore` | Real-time game state & user stats |
| **Local Storage** | `shared_preferences` | Offline user session cache |
| **QR Generation** | `qr_flutter` | Render invite QR codes |
| **QR Scanning** | `mobile_scanner` | Camera-based QR code reader |
| **Sharing** | `share_plus` | Native share sheet for invite links |
| **State Mgmt** | `bloc` (available) / Singletons | Controller-based state management |
| **Font** | HappyMonkey (bundled) | Custom playful typography |

---

## 🚀 Getting Started

### Prerequisites

- **Flutter SDK** ≥ 3.10 — [Install Flutter](https://docs.flutter.dev/get-started/install)
- **Firebase project** configured with Anonymous Auth & Firestore enabled
- **Android Studio** or **Xcode** for platform-specific builds

### Installation

```bash
# 1. Clone the repository
git clone https://github.com/<your-username>/tic_tac_toe.git
cd tic_tac_toe

# 2. Install dependencies
flutter pub get

# 3. Configure Firebase (if not already done)
#    Place google-services.json (Android) and GoogleService-Info.plist (iOS/macOS)
#    in their respective platform directories, or run:
flutterfire configure

# 4. Run the app
flutter run
```

### Supported Platforms

| Platform | Status |
|---|---|
| Android | ✅ Supported |
| iOS | ✅ Supported |
| macOS | ✅ Supported |
| Web | ✅ Supported |
| Windows | ✅ Supported |
| Linux | ✅ Supported |

---

## 🧪 Running Tests

```bash
flutter test
```

Test files are located in the `test/` directory.

---

## 📖 Screen Flow

```mermaid
stateDiagram-v2
    [*] --> SplashScreen
    SplashScreen --> HomeScreen : User exists in local storage
    SplashScreen --> WelcomeScreen : No saved user

    WelcomeScreen --> HomeScreen : Registration success

    HomeScreen --> NewGameSheet : "Play with friend"
    HomeScreen --> GameScreen : "Play with phone" (vs AI)

    NewGameSheet --> CreateGameScreen : "Create new game"
    NewGameSheet --> JoinGameScreen : "Join board"

    CreateGameScreen --> GameScreen : Host taps "Done"
    JoinGameScreen --> GameScreen : Guest joins successfully

    GameScreen --> HomeScreen : Game over / Quit

    state GameScreen {
        [*] --> WaitingForData
        WaitingForData --> Playing : Firestore snapshot received
        Playing --> GameOver : Win or Draw detected
    }
```

---

## 🎨 Theme & Design Tokens

| Token | Hex | Usage |
|---|---|---|
| `backgroundShade` | `#E9D8A6` | Scaffold / canvas background |
| `primaryColor` | `#CA6702` | Buttons, accents, body text |
| `secondaryColor` | `#FBBC04` | "vs" label, highlights |
| `player1Color` | `#CC0490` | Player X active indicator |
| `player2Color` | `#0A9396` | Player O active indicator |
| `quitColor` | `#C5221F` | Quit / destructive actions |

Typography uses the bundled **HappyMonkey** font family across all text styles.

---

## 📄 License

This project is private and not published to pub.dev. See the `pubspec.yaml` for details.

---

<p align="center">
  Built with ❤️ using Flutter & Firebase
</p>
