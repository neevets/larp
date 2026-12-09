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
- `crates/larp-pipeline` — render pipeline
- `crates/larp-game` — game-layer integration
- `crates/larp-tracy` — Tracy profiler integration
- `crates/larp` — main app (apps/)

## Build

```bash
cargo build --workspace --locked
cargo test --workspace --locked
cargo clippy --workspace --all-targets --locked -- -D warnings
cargo fmt --all --check
```

## CI

`.github/workflows/ci.yml` — 5-job DAG:

1. **hygiene** (ubuntu): binary/BiDi/Trojan-Source guards, LF line endings
2. **clippy** (windows, needs hygiene): `-D warnings`, `--locked`
3. **test-default** (windows, needs hygiene): `cargo test`, PSO blob test, release artifact
4. **test-diagnostics** (windows, needs hygiene): `--features diagnostics`, `--test-threads=1`
5. **check** (ubuntu, rollup gate): branch protection target

Docs-only PRs skip Windows runners (fast path filter).

## Clippy

`-D warnings` is enforced. All lints must pass before push (pre-push hook).

Let-chains (`if cond && let Some(x) = expr`) are used throughout — stable since Rust 1.64.

## Features

- `diagnostics` — extra debug/profiling support, tested separately in CI

## Hooks

`.claude/settings.json` — pre-push hook runs `cargo clippy` and `cargo fmt --check` before every `git push`.
