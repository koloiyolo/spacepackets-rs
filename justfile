all: check build clippy embedded test check-fmt docs coverage

clippy:
  cargo clippy --workspace --all-targets --all-features -- -D warnings

fmt:
  cargo fmt --all

check-fmt:
  cargo fmt --all -- --check

check:
  cargo check --workspace --all-features --all-targets

embedded:
  cargo build --target thumbv7em-none-eabihf --no-default-features
  cargo build --target thumbv6m-none-eabi --no-default-features

test:
  cargo nextest run -p spacepackets --all-features
  cargo test -p spacepackets --doc

build:
  cargo build --workspace --all-features

docs:
  RUSTDOCFLAGS="--cfg docsrs -Z unstable-options --generate-link-to-definition" cargo +nightly doc -p spacepackets --all-features --no-deps

docs-html:
  RUSTDOCFLAGS="--cfg docsrs -Z unstable-options --generate-link-to-definition" cargo +nightly doc -p spacepackets --all-features --open

coverage:
  cargo llvm-cov nextest -p spacepackets

coverage-html:
  cargo llvm-cov nextest -p spacepackets --html --open

# The crate forbids unsafe code, so the fuzzers run without a sanitizer. That works on stable.
# Runs one fuzz target until the first failure. Extra arguments go to cargo fuzz.
fuzz target *args:
  cargo fuzz run --sanitizer none {{target}} {{args}}

# Runs every fuzz target for the given number of seconds.
fuzz-all seconds="60":
  for target in fuzz/fuzz_targets/*.rs; do \
    just fuzz "$(basename "$target" .rs)" -- -max_total_time={{seconds}} || exit 1; \
  done
