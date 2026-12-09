# larp

Rust workspace — Windows GPU emulator/compatibility layer.

## Workspace

- `crates/larp-core` — shared types and primitives
- `crates/larp-pe` — PE/COFF binary parsing
- `crates/larp-loader` — binary loading and relocation
- `crates/larp-hle` — high-level emulation
- `crates/larp-gpu` — GPU abstraction
- `crates/larp-shader` — shader compilation and lowering
- `crates/larp-formats` — file format support
- `crates/larp-pipeline` — data conversion and caching
- `crates/larp-game` — game-layer integration
- `crates/larp-tracy` — Tracy profiler integration
- `apps/larp` — main application

## Build

Run these commands on Windows with the C++ Build Tools and Windows SDK installed.

```bash
cargo build --workspace --locked
cargo test --workspace --locked
cargo clippy --workspace --all-targets --locked -- -D warnings
```

## CI

`.github/workflows/ci.yml` — 5-job DAG:

1. **hygiene** (ubuntu): binary/BiDi/Trojan-Source guards, LF line endings
2. **clippy** (Windows, needs hygiene): default and `diagnostics` builds with `-D warnings`
3. **test-default** (windows, needs hygiene): `cargo test`, PSO blob test, release artifact
4. **test-diagnostics** (Windows, needs hygiene): workspace check and shader tests with `diagnostics`
5. **check** (ubuntu, rollup gate): branch protection target

Docs-only PRs skip build and test steps in the two test jobs. Clippy still runs.

## Clippy

CI treats Clippy warnings as errors.

The workspace uses Rust 2024 let chains, stabilized in Rust 1.88.

## Features

- `diagnostics` — extra debug/profiling support, tested separately in CI

## Hooks

The Claude Code hook in `.claude/settings.json` runs default-feature Clippy from the checkout root before a matching Bash `git push` command.
