# Contributing to GhostType

Thanks for your interest in GhostType! This guide covers everything you need to start contributing.

## Development Setup

### Prerequisites

- macOS 14+ (Sonoma or later)
- Xcode Command Line Tools: `xcode-select --install`
- Rust toolchain: [rustup.rs](https://rustup.rs)

### Clone and Build

```bash
git clone https://github.com/Iteractive-Development/ghosttype.git
cd ghosttype
cargo build
```

### Run Tests

```bash
# All tests (unit + integration)
cargo test --workspace

# Lint
cargo clippy --all-targets --all-features -- -D warnings

# Format check
cargo fmt --all --check
```

Some tests are marked `#[ignore]` because they require macOS Accessibility permissions. To run them locally:

1. Open **System Settings → Privacy & Security → Accessibility**
2. Enable your terminal (Terminal.app, iTerm2, etc.)
3. Run: `cargo test -- --ignored`

## Project Structure

GhostType is a Cargo workspace with these crates:

| Crate | Purpose |
|-------|---------|
| `ghosttype` | CLI binary, main event loop, platform wiring |
| `ghosttype-core` | Platform traits, completion engine, FIM, pipeline |
| `ghosttype-ax` | macOS Accessibility focus monitoring |
| `ghosttype-overlay` | NSPanel ghost text rendering |
| `ghosttype-keyboard` | CGEvent keyboard interception |
| `ghosttype-text-inject` | AX + CGEvent text insertion |
| `ghosttype-permissions` | macOS permission checks |
| `ghosttype-config` | TOML configuration persistence |
| `ghosttype-model` | Model registry, download, verification |
| `ghosttype-sys` | llama.cpp FFI bindings |
| `ghosttype-onboarding` | First-run setup wizard |
| `ghosttype-stats` | Completion statistics (SQLite) |
| `ghosttype-atspi` | Linux AT-SPI backend (experimental) |

## Code Standards

- **Rust edition 2021**, stable toolchain
- `cargo clippy` must pass with zero warnings (`-D warnings`)
- `cargo fmt` must pass (no custom rustfmt.toml)
- All new code must have tests — aim for >80% coverage on new modules
- Public APIs must have doc comments (`///` and `//!`)
- Error types use `thiserror` — no `Box<dyn Error>` in public APIs

### Commit Conventions

We use [Conventional Commits](https://www.conventionalcommits.org/):

```
feat(ax): add text field selection range detection
fix(overlay): correct coordinate conversion for multi-display setups
docs(readme): add model comparison table
test(engine): add debounce edge case tests
refactor(config): simplify TOML deserialization
```

### Branching

- `main` — stable, CI must always be green
- Feature branches: `feat/short-description`
- Bugfix branches: `fix/short-description`

## Pull Request Process

1. Fork the repository
2. Create a feature branch from `main`
3. Make your changes
4. Ensure all CI checks pass:
   ```bash
   cargo test --workspace
   cargo clippy --all-targets --all-features -- -D warnings
   cargo fmt --all --check
   ```
5. Push and open a PR against `main`
6. Address review feedback

### PR Title

Use conventional commit format: `feat(scope): description` or `fix(scope): description`.

### PR Description

Include:
- What changed and why
- How to test it
- Any breaking changes
- Related issues (e.g., `Closes #42`)

## Model Contributions

GhostType uses fine-tuned FIM models. If you want to contribute model improvements:

1. See `docs/MODEL_TRAINING.md` for training pipeline details
2. Models must pass quality benchmarks (exact match >45% on eval set)
3. Submit quantized GGUF variants (Q4_K_M, Q5_K_M, Q8_0)
4. Include SHA256 hashes and a model card with training details

## Reporting Issues

- **Bug reports**: Use the Bug Report template — include macOS version, GhostType version, steps to reproduce
- **Feature requests**: Use the Feature Request template — describe the use case, not just the solution

## Questions?

Open a [Discussion](https://github.com/Iteractive-Development/ghosttype/discussions) for questions that aren't bugs or feature requests.
