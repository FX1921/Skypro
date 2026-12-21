# Optional Rust panel helpers

The default build keeps the Swift implementations and requires no Rust toolchain.
Setting `RUST_PANEL=1` selects the Rust helpers when building the macOS UI.
This option uses `rustc` (1.82 or newer) with the `aarch64-apple-darwin` target.
There are no third-party crates or runtime services.

Run `bash tests/test_rust_panel.sh` from the repository root to test both implementations
without launching the application. The test compiles the production Swift wrappers,
checks the badge policy and compares language, version and layout results.

- Swift owns preferences, locale change notifications, screen selection and observer lifetimes.
- Rust borrows UTF-8 bytes for one call. Non-ASCII tags and versions fall back to Swift
  so that character boundaries match. Version components are compared lazily using
  the existing numeric rules, including zero for invalid or overflowing components.
- Hidden badge refreshes are skipped only with both lifecycle observers installed.
  Explicit refreshes and reopening the panel still check the current state.
