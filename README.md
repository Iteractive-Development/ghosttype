# GhostType

> AI-powered inline code completion for macOS — runs locally, zero latency, full privacy.

[![CI](https://github.com/Iteractive-Development/ghosttype/actions/workflows/ci.yml/badge.svg)](https://github.com/Iteractive-Development/ghosttype/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Downloads](https://img.shields.io/github/downloads/Iteractive-Development/ghosttype/total.svg)](https://github.com/Iteractive-Development/ghosttype/releases)

GhostType watches your text cursor and predicts what you'll type next — right in the editor you're already using. It uses a fine-tuned FIM (Fill-In-the-Middle) model running via llama.cpp on your Mac's GPU, so completions appear in under 100ms with no cloud dependency.

## Features

- **Inline ghost text overlay** — completions appear as translucent text at your cursor position
- **Local inference** — GGUF models run on Apple Silicon via Metal; no data leaves your machine
- **Multi-editor support** — works in any text field that macOS Accessibility can see (VS Code, Xcode, Terminal, browsers, etc.)
- **Dual text injection** — AXUIElement primary with CGEvent fallback for Electron apps
- **Smart context** — 512-char prefix + 128-char suffix window with Unicode-aware boundary detection
- **Adaptive debounce** — only triggers after you stop typing (configurable, default 300ms)
- **Keyboard-driven** — Tab to accept, Escape to dismiss, no mouse needed
- **Onboarding wizard** — first-run setup: download model, grant permissions, try a demo
- **Completion statistics** — local SQLite dashboard showing accept rates, latency, per-app breakdown

## Install

### Homebrew (recommended)

```bash
brew install --cask ghosttype
```

### Manual

Download the latest `.dmg` from [Releases](https://github.com/Iteractive-Development/ghosttype/releases), open it, and drag GhostType to your Applications folder.

## Quick Start

1. Launch GhostType — the onboarding wizard guides you through setup
2. Grant Accessibility and Input Monitoring permissions when prompted
3. Choose a model tier (1.7B for speed, 4B for quality)
4. Open any text editor and start typing — ghost text appears at your cursor

## Architecture

GhostType is a 10-crate Rust workspace:

```
ghosttype/                   # CLI binary — event loop, platform wiring
├── ghosttype-core/          # Platform traits, completion engine, FIM, pipeline
├── ghosttype-ax/            # macOS AX focus monitoring (AXObserver + CFRunLoop)
├── ghosttype-overlay/       # NSPanel ghost text rendering (objc2-app-kit)
├── ghosttype-keyboard/      # CGEvent tap for Tab/Escape interception
├── ghosttype-text-inject/   # AX + CGEvent dual-strategy text insertion
├── ghosttype-permissions/   # macOS permission checks (Accessibility, Input Monitoring)
├── ghosttype-config/        # TOML config persistence
├── ghosttype-model/         # GGUF model registry, download, SHA256 verification
├── ghosttype-sys/           # llama.cpp FFI bindings with KV cache reuse
├── ghosttype-onboarding/    # First-run wizard (model download, permissions, demo)
├── ghosttype-stats/         # SQLite statistics storage
└── ghosttype-atspi/         # Linux AT-SPI backend (experimental)
```

The completion pipeline runs a 60Hz tick loop:

```
FocusMonitor → Debouncer → FIM Prompt → llama.cpp Inference → Post-process → Overlay
     ↑                                                            ↓
KeyboardInterceptor ←←←←←←← Tab: Accept / Escape: Dismiss ←←←←←←┘
```

## Development

### Prerequisites

- macOS 14+ (Sonoma or later)
- Xcode Command Line Tools
- Rust stable (`rustup`)

### Build

```bash
git clone https://github.com/Iteractive-Development/ghosttype.git
cd ghosttype
cargo build --release
```

### Run Tests

```bash
cargo test
cargo clippy -- -D warnings
cargo fmt --check
```

### Run Locally

```bash
cargo run --release
```

Note: Some integration tests are marked `#[ignore]` because they require Accessibility permissions. To run them:

```bash
# Grant Terminal/iterm2 Accessibility in System Settings → Privacy & Security
cargo test -- --ignored
```

## Models

GhostType uses quantized GGUF models fine-tuned for fill-in-the-middle completion:

| Model | Quantization | Size | RAM Required | Speed | Quality |
|-------|-------------|------|-------------|-------|---------|
| Qwen3-1.7B | Q4_K_M | ~1 GB | 2 GB | Fastest | Good |
| Qwen3-1.7B | Q5_K_M | ~1.2 GB | 2 GB | Fast | Better |
| Qwen3-1.7B | Q8_0 | ~1.7 GB | 3 GB | Fast | Best (1.7B) |
| Qwen3-4B | Q4_K_M | ~2.3 GB | 4 GB | Moderate | Very Good |
| Qwen3-4B | Q5_K_M | ~2.7 GB | 4 GB | Moderate | Great |
| Qwen3-4B | Q8_0 | ~4 GB | 6 GB | Moderate | Best (4B) |

Models are downloaded automatically during onboarding from HuggingFace.

> **Status:** Model training and evaluation is in progress. Public model downloads will be available once quality targets are met. Track progress in the [Model Evaluation Report](https://github.com/Iteractive-Development/ghosttype/issues?q=label%3Amodels).

## Configuration

Config file: `~/Library/Application Support/ghosttype/config.toml`

```toml
[model]
name = "ghosttype-qwen3-1.7b-Q4_K_M"
ram_budget_mb = 4096

[pipeline]
debounce_ms = 300
max_completion_chars = 256

[overlay]
font_size = 14
opacity = 0.4
color = "#888888"
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for development setup, code standards, and PR workflow.

## License

MIT — see [LICENSE](LICENSE).
