#!/bin/bash
# Test the two UI implementations without launching the app or touching user preferences.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .build
out=$(mktemp -d "$PWD/.build/panel-test.XXXXXXXX")
trap 'rm -rf "$out"' EXIT
export MACOSX_DEPLOYMENT_TARGET=13.0
rustc --edition=2021 -D warnings --test src/ui/rust/panel.rs -o "$out/unit"
"$out/unit"
rustc --edition=2021 -D warnings --crate-type staticlib -O -C panic=abort -C lto=fat \
    src/ui/rust/panel.rs -o "$out/libskypro_panel.a"
common=(-O -swift-version 5 -warnings-as-errors -parse-as-library
        -module-cache-path .build/modcache src/ui/Localization.swift
        src/ui/PanelPresentation.swift tests/test_rust_panel.swift)
swiftc "${common[@]}" -o "$out/reference"
swiftc "${common[@]}" -D RUST_PANEL -I src/ui/rust -L "$out" -lskypro_panel -o "$out/candidate"
for variant in reference candidate; do
    home="$out/$variant-home"
    mkdir -p "$home"
    HOME="$home" CFFIXED_USER_HOME="$home" "$out/$variant" > "$out/$variant.txt"
done
cmp "$out/reference.txt" "$out/candidate.txt"
echo "PASS: Swift / Rust panel tests"
