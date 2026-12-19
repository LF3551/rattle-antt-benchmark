# rattle-antt-benchmark

Scripts and test files behind the article
[Anthropic Rattle Explained](https://www.alekseialeinikov.com/en/blog/topics/ai/anthropic-rattle-explained-verified-language-vs-rust)
([Deutsch](https://www.alekseialeinikov.com/de/blog/topics/ai/anthropic-rattle-erklaert-verifizierte-sprache-vs-rust)).

It does two things with the [Rattle](https://github.com/anthropics/rattle) repository at the commit pinned in `config.json`:

1. Counts raw lines of Rattle code and AnTT specifications and proofs per scope.
2. Builds the AnTT proof checker and runs four small projects through it: a true statement, a false one, a proof hole, and a false statement declared as an axiom.

It does not build the Rattle compiler.

## Run

```sh
./scripts/fetch.sh            # clone the pinned commit into ./work
./scripts/count-lines.sh      # line counts
./scripts/build-antt.sh       # cargo build of antt and antt-core, with time and peak memory
./scripts/run-checks.sh       # the four test projects and the standard library
./scripts/run-checks.sh --mathlib   # also the Mathlib translation (several minutes, about 11 GiB)
```

You need git, Python 3, a Rust toolchain with Cargo and a C compiler. The AnTT build peaks at about 9 GiB of memory.

## What each check shows

| Check | Question it answers |
|---|---|
| Line counts | How much specification and proof stands beside each line of Rattle code, for the compiler, the standard library and the zlib example |
| AnTT build | Whether the checker builds outside the tested platform, and whether the time and memory figures in its README hold |
| `tests/true` | That a correct statement is admitted, and how long a small check takes |
| `tests/false` | That a false statement is refused, and what the error message tells you |
| `tests/hole` | That an unfinished proof does not pass as finished |
| `tests/axiom` | That a false statement is admitted once it is declared as an axiom and allowed by a flag, so a pipeline must read the printed axiom list and not only the "admitted" count |
| Standard library and Mathlib | How fast the checker is on thousands to hundreds of thousands of declarations |

The measured values and what follows from them are in the article. This repository holds only the code to repeat the runs.

## Test files

| Folder | Statement | Expected |
|---|---|---|
| `tests/true` | `sum (7 ∷ 8 ∷ 9 ∷ []) ≡ 24` | 3 declarations admitted, exit 0 |
| `tests/false` | the same with `≡ 25` | `TypeMismatch`, exit 1 |
| `tests/hole` | `≡ 25` with the proof left as `?` | 1 hole, exit 1 |
| `tests/axiom` | `≡ 25` declared as an axiom | `AxiomNotAccepted`, exit 1; admitted with `--allow-axioms` |

`tests/true` is the example from AnTT's README. The others change one line of it.

## Limits

- Line counts are raw: blank lines and comments are included, and symlinked files count where they are linked.
- Anthropic vouches for AnTT verdicts on x86-64 Linux only. On macOS AnTT compiles, but runs without its cache and without the proved kernel, so treat results there as a trial run.
- Rattle and AnTT are a research preview that is not security audited. Do not run them on input you do not trust.

## License

Scripts: MIT. The test files derive from the AnTT README example (Apache 2.0, Copyright 2026 Anthropic PBC).
