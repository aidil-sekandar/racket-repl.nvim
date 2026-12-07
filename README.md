# racket-repl.nvim

A lightweight, DrRacket-inspired Racket execution and testing environment for Neovim.

> **Status:** Early development — working toward v0.1.0.

## Goals

- Run Racket source files inside Neovim.
- Provide a dedicated Racket console powered by `toggleterm.nvim`.
- Display HtDP test summaries and individual failures.
- Automatically open a test-results dock when tests fail.
- Preserve the latest test results between runs.
- Allow the console and test-results dock to be toggled independently.

## Planned Commands

| Command | Description |
|---|---|
| `:RacketRun` | Execute the current Racket file |
| `:RacketConsole` | Toggle the dedicated Racket console |
| `:RacketTests` | Toggle the test-results dock |

## Dependencies

- Neovim
- Racket
- [toggleterm.nvim](https://github.com/akinsho/toggleterm.nvim)

## Design Philosophy

**Neovim-first, DrRacket-inspired.**

The plugin aims to bring convenient Racket execution and testing workflows into Neovim without recreating the entire DrRacket IDE.

It is designed to complement `racket-lang.nvim` but does not require it.

## License

MIT
