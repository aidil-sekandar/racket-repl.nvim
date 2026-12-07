<div align="center">
  <img
    src="https://raw.githubusercontent.com/devicons/devicon/master/icons/neovim/neovim-original.svg"
    alt="Neovim"
    width="75"
    height="75"
  />
  &nbsp;&nbsp;&nbsp;
  <img
    src="https://raw.githubusercontent.com/devicons/devicon/master/icons/racket/racket-original.svg"
    alt="Racket"
    width="75"
    height="75"
  />

  <h1>racket-repl.nvim</h1>

  <p>
    A lightweight, DrRacket-inspired execution and testing
    environment for Racket in Neovim.
  </p>
</div>


`racket-repl.nvim` provides a persistent interactive REPL, asynchronous program execution, and a dedicated test-results window, with a particular focus on the *How to Design Programs* (HtDP) teaching languages.

Built for developers of students who want to write, run, and test Racket programs without leaving Neovim.

## Screenshot

<img width="1658" height="883" alt="Screenshot racket-repl" src="https://github.com/user-attachments/assets/a08d33a7-36a4-4feb-b2ee-bab5fe588582" />

## Features

- **Interactive REPL** — A persistent Racket console powered by [toggleterm.nvim](https://github.com/akinsho/toggleterm.nvim).
- **Asynchronous execution** — Run Racket programs without blocking the editor.
- **HtDP test integration** — Detect and summarize `check-expect` test results.
- **Dedicated test-results window** — Display test failures with expected and actual values.
- **Failure navigation** — Jump directly to the source of a failed test.
- **Automatic failure reporting** — Open the test-results window when tests fail.
- **Independent windows** — Toggle the console and test-results window separately.
- **Theme-aware highlighting** — Use Neovim's built-in diagnostic highlight groups.

## Requirements

- Neovim 0.10+
- [Racket](https://racket-lang.org/) installed and available in `PATH`
- [toggleterm.nvim](https://github.com/akinsho/toggleterm.nvim)
- [lazy.nvim](https://github.com/folke/lazy.nvim) or another compatible plugin manager

Verify your Racket installation:

```bash
racket --version
```

## Installation

Using [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "aidil-sekandar/racket-repl.nvim",
  lazy = false,
  dependencies = {
    "akinsho/toggleterm.nvim",
  },
  opts = {
    console = {
      height = 15,
    },
    tests = {
      auto_open = "on_failure",
      position = "right",
    },
  },
  keys = {
    { "<leader>rr", "<cmd>RacketRun<CR>", desc = "Run Racket file" },
    { "<leader>rt", "<cmd>RacketConsole<CR>", desc = "Toggle Racket console" },
    { "<leader>re", "<cmd>RacketTests<CR>", desc = "Toggle Racket tests" },
  },
}
```

The plugin uses ToggleTerm for its interactive console. Ensure ToggleTerm is initialized in your Neovim configuration:

```lua
require("toggleterm").setup({
  direction = "horizontal",
  start_in_insert = true,
})
```

If ToggleTerm is already configured, you can keep your existing settings.

## Usage

### 1. Run a Racket program

Open a `.rkt` file and execute:

```vim
:RacketRun
```

The plugin saves no files automatically, so save your changes before running the command.

For example, a program using HtDP's Beginner Student Language:

```racket
#lang htdp/bsl

(define (square x)
  (* x x))

(check-expect (square 4) 16)
(check-expect (square 5) 30)
```

When executed, the plugin runs the program asynchronously, invokes the Racket test engine, and parses the test results.

In this example, one test passes and one fails. The test-results window opens automatically and displays the failure.

The program runs in a separate process, independently of the interactive REPL.

### 2. Interactive Racket console

Open the Racket REPL:

```vim
:RacketConsole
```

The console opens in a horizontal terminal split.

You can evaluate expressions interactively:

```text
Welcome to Racket
> (+ 2 3)
5
> (define x 42)
> (* x 2)
84
>
```

Running `:RacketConsole` again hides the console without terminating the Racket process.

Reopening the console restores the existing session, including previously defined variables and functions.

The console is separate from `:RacketRun`. Running a file does not currently load its definitions into the interactive REPL.

### 3. Test-results window

Open or close the test-results window:

```vim
:RacketTests
```

Example output:

```text
Racket Tests
───────────────────────────────────
Ran 2 tests: 1 passed, 1 failed

✗ check-expect.rkt:7
  Expected: 30
  Actual:   25
```

When multiple tests fail, each failure is displayed separately.

When all tests pass, the window displays a success message.

The test-results buffer preserves the most recent results when hidden and reopened. Results are updated when another run produces a recognized test summary.

### 4. Navigate to a failing test

Inside the test-results window, position your cursor on a failure heading and press `Enter`.

Neovim jumps to the corresponding source location.

Press `q` to close the test-results window.

## Commands

| Command | Description |
|---|---|
| `:RacketRun` | Run the current Racket file and process its test results |
| `:RacketConsole` | Toggle the persistent interactive Racket REPL |
| `:RacketTests` | Toggle the test-results window |

## Keybindings

The plugin does not define global keybindings automatically. Users can choose their preferred shortcuts.

The following mappings are recommended:

| Keybinding | Action |
|---|---|
| `<leader>rr` | Run the current Racket file |
| `<leader>rt` | Toggle the interactive Racket REPL |
| `<leader>re` | Toggle the test-results window |

These bindings are already included in the lazy.nvim installation example.

Alternatively, configure them manually:

```lua
vim.keymap.set("n", "<leader>rr", "<cmd>RacketRun<CR>", {
  desc = "Run Racket file",
})

vim.keymap.set("n", "<leader>rt", "<cmd>RacketConsole<CR>", {
  desc = "Toggle Racket console",
})

vim.keymap.set("n", "<leader>re", "<cmd>RacketTests<CR>", {
  desc = "Toggle Racket tests",
})
```

### Test-results navigation

The test-results buffer provides built-in buffer-local mappings:

| Key | Action |
|---|---|
| `<CR>` (Enter) | Jump to the selected test failure |
| `q` | Close the test-results window |

These mappings only apply inside the test-results buffer.

## Configuration

Default configuration:

```lua
require("racket_repl").setup({
  console = {
    height = 15,
  },
  tests = {
    auto_open = "on_failure",
    position = "right",
  },
})
```

When using lazy.nvim, these options can be supplied through the `opts` field.

### Console settings

| Option | Default | Description |
|---|---|---|
| `console.height` | `15` | Height of the horizontal REPL window |

The REPL currently uses ToggleTerm terminal number `99` to keep it separate from the default terminal.

This number is fixed in v0.1.0 and is not yet configurable.

### Test settings

| Option | Default | Description |
|---|---|---|
| `tests.auto_open` | `"on_failure"` | Controls automatic opening of the test-results window |
| `tests.position` | `"right"` | Reserved for future layout customization |

Supported `tests.auto_open` values:

| Value | Behavior |
|---|---|
| `"on_failure"` | Open automatically when tests fail |
| `"always"` | Open whenever a test summary is detected |
| `"never"` | Keep the window closed unless opened manually |

The `"never"` setting disables automatic opening. It does not prevent test results from being collected.

The `tests.position` option is currently reserved for future layout improvements and does not provide full positioning control in v0.1.0.

## How It Works

`racket-repl.nvim` separates program execution, test processing, and user-interface management into individual Lua modules.

```text
racket-repl.nvim/
├── lua/
│   └── racket_repl/
│       ├── init.lua        # Public API and configuration
│       ├── runner.lua      # Asynchronous execution
│       ├── parser.lua      # Test-output parsing
│       ├── console.lua     # Interactive Racket REPL
│       └── tests.lua       # Test-results UI and navigation
├── plugin/
│   └── racket-repl.lua     # Neovim user commands
├── tests/
│   └── check-expect.rkt    # Example test program
├── README.md
└── LICENSE
```

### Execution

The runner uses Neovim's `vim.system()` API to launch a separate Racket process.

For the current HtDP testing workflow, execution is equivalent to:

```bash
racket \
  -e '(require test-engine/racket-tests)' \
  -t program.rkt \
  -e '(test)'
```

The process runs asynchronously, allowing Neovim to remain responsive.

### Test parsing

The parser reads the Racket test engine's textual output and extracts:

- Total number of tests
- Number of passed and failed tests
- Actual and expected values
- Source filenames, line numbers, and columns

These results are passed to the test-results interface.

### Test-results interface

The test-results window uses a native Neovim scratch buffer.

It provides read-only output, diagnostic highlighting, and navigation to failed tests.

### Interactive console

The REPL is implemented using ToggleTerm's `Terminal` API.

It maintains a dedicated terminal instance, allowing the Racket process to persist between window toggles.

## Current Limitations

Version 0.1.0 focuses on providing a usable foundation for HtDP development.

- **HtDP-oriented execution:** The runner is primarily designed for teaching-language programs using the Racket test engine.
- **Text-based parsing:** Test detection depends on the output format produced by the Racket test engine.
- **Separate REPL and execution:** Running a file does not automatically load it into the interactive console.
- **Limited output interface:** General program output is not yet displayed in a dedicated execution-output window.
- **Basic window management:** The console and test-results window can be toggled independently, but their layout is not fully coordinated in every scenario.
- **Fixed terminal number:** The interactive console currently uses ToggleTerm terminal number `99`.
- **Limited language awareness:** Execution behavior is not yet selected automatically based on the Racket language declaration.

## Related Project

### [racket-lang.nvim](https://github.com/aidil-sekandar/racket-lang.nvim)

A separate Neovim plugin that provides a DrRacket-inspired language selector for Racket source files.

It supports standard Racket languages and the HtDP teaching languages.

`racket-lang.nvim` and `racket-repl.nvim` are designed to complement each other, but neither plugin requires the other.

## License

Distributed under the MIT License. See [LICENSE](LICENSE) for details.
