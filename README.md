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

`racket-repl.nvim` provides a persistent interactive REPL, asynchronous program execution, and dedicated test-results and error-reporting windows, with a particular focus on the *How to Design Programs* (HtDP) teaching languages.

Built for developers and students who want to write, run, debug, and test Racket programs without leaving Neovim.

## Screenshot

<img width="1658" height="883" alt="Screenshot racket-repl" src="https://github.com/user-attachments/assets/a08d33a7-36a4-4feb-b2ee-bab5fe588582" />

## Features

- **Interactive REPL** — A persistent Racket console powered by [toggleterm.nvim](https://github.com/akinsho/toggleterm.nvim).
- **Asynchronous execution** — Run Racket programs without blocking the editor.
- **HtDP test integration** — Detect and summarize `check-expect` test results.
- **Dedicated test-results window** — Display test failures with expected and actual values.
- **Error reporting** — Automatically display syntax and runtime errors in a dedicated window.
- **Error navigation** — Jump to the source of an error when location information is available.
- **Failure navigation** — Jump directly to the source of a failed test.
- **Automatic failure reporting** — Open the test-results window when tests fail.
- **Independent windows** — Manage the console, test-results window, and error window separately.
- **Theme-aware highlighting** — Use Neovim's built-in diagnostic highlight groups.

## Requirements

- Neovim 0.10+
- [Racket](https://racket-lang.org/) installed and available in `PATH`
- [toggleterm.nvim](https://github.com/akinsho/toggleterm.nvim)
- A compatible Neovim plugin manager, such as [lazy.nvim](https://github.com/folke/lazy.nvim)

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
    errors = {
      height = 10,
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

The plugin does not save files automatically, so save your changes before running the command.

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

### 5. Error reporting

When a Racket program encounters a syntax or runtime error, the plugin automatically opens a dedicated **Racket Errors** window.

For example, a syntax error may produce:

```text
Racket Errors
───────────────────────────────────

✗ test_racket.rkt:3:6
  cond: expected a clause with a question and an answer
  at: 1
  in: (cond 1 empty)
  location...:
   test_racket.rkt:3:6
```

The error window:

- Displays the error message returned by Racket.
- Highlights error headings using Neovim's diagnostic colors.
- Replaces previous error output when another execution fails.
- Closes automatically when execution succeeds.
- Operates independently of the interactive REPL and test-results window.

When a source location is available, press `<CR>` inside the error window to jump to the corresponding line and column.

Press `q` to close the window.

#### Runtime errors

Runtime errors are also displayed in the error window.

For example:

```text
Racket Errors
───────────────────────────────────

✗ Execution Error
  add-two: arity mismatch;
   the expected number of arguments does not match the given number
    expected: 1
    given: 2
    context...:
     body of "/path/to/program.rkt"
```

Some runtime errors do not provide precise line and column information.

These errors are still displayed, but source navigation is unavailable when the location cannot be determined.

### Memory Limit Protection

`racket-repl.nvim` supports application-level memory limits to prevent runaway Racket programs from consuming excessive memory.

Each execution runs under a Racket custodian with a configurable memory limit. If the execution exceeds the limit, the plugin stops the managed computation and displays an error in the Racket Errors window.

**Configuration**

```lua
execution = {
    memory_limit_mb = 256,
},
```

The default limit is **256 MiB**.

**Note:** Memory limits are managed by Racket's custodian system, not enforced as a strict operating-system process limit. The limit may be exceeded temporarily, and unexpected worker termination may also be reported as a memory-limit error.


## Commands

| Command | Description |
|---|---|
| `:RacketRun` | Run the current Racket file and process its results |
| `:RacketConsole` | Toggle the persistent interactive Racket REPL |
| `:RacketTests` | Toggle the test-results window |

The error window opens automatically when execution fails and does not currently have a dedicated user command.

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

### Window navigation

The test-results and error windows provide built-in buffer-local mappings.

| Window | Key | Action |
|---|---|---|
| Racket Tests | `<CR>` | Jump to the selected test failure |
| Racket Tests | `q` | Close the test-results window |
| Racket Errors | `<CR>` | Jump to the error location, if available |
| Racket Errors | `q` | Close the error window |

These mappings only apply inside their respective buffers.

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
  errors = {
    height = 10,
  },
})
```

When using lazy.nvim, these options can be supplied through the `opts` field.

### Console settings

| Option | Default | Description |
|---|---|---|
| `console.height` | `15` | Height of the horizontal REPL window |

The REPL currently uses ToggleTerm terminal number `99` to keep it separate from the default terminal.

This number is fixed in v0.1.1 and is not yet configurable.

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

The `tests.position` option is currently reserved for future layout improvements and does not provide full positioning control.

### Error settings

| Option | Default | Description |
|---|---|---|
| `errors.height` | `10` | Height of the error window when opened as a horizontal split |

The error window opens automatically when execution fails.

When execution succeeds, the window closes automatically.

If the interactive console is visible, the error window opens beside it. Otherwise, it opens as a horizontal split.

The error interface uses a native Neovim scratch buffer rather than a separate terminal process.

## How It Works

`racket-repl.nvim` separates program execution, test processing, error reporting, and user-interface management into individual Lua modules.

```text
racket-repl.nvim/
├── lua/
│   └── racket_repl/
│       ├── init.lua        # Public API and configuration
│       ├── runner.lua      # Asynchronous execution
│       ├── parser.lua      # Test-output parsing
│       ├── console.lua     # Interactive Racket REPL
│       ├── tests.lua       # Test-results UI and navigation
│       └── errors.lua      # Error display and source navigation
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

The runner captures the program's standard output, standard error, and exit status.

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

The window can be hidden and reopened without losing the most recent results.

### Error reporting

When execution fails, the plugin captures Racket's error output and displays it in a dedicated scratch-buffer window.

The error parser looks for source locations in the following format:

```text
filename:line:column
```

When a location is available at the beginning of the error output, the plugin stores it for source navigation.

Error messages without recognizable source locations remain visible, but navigation is unavailable.

The error window uses Neovim's built-in diagnostic highlighting and automatically closes after successful execution.

### Interactive console

The REPL is implemented using ToggleTerm's `Terminal` API.

It maintains a dedicated terminal instance, allowing the Racket process to persist between window toggles.

The REPL operates independently of asynchronous file execution, test parsing, and error reporting.

## Current Limitations

Version 0.1.1 focuses on providing a usable foundation for HtDP development.

- **HtDP-oriented execution:** The runner is primarily designed for teaching-language programs using the Racket test engine.
- **Text-based parsing:** Test detection depends on the output format produced by the Racket test engine.
- **Separate REPL and execution:** Running a file does not automatically load it into the interactive console.
- **Limited output interface:** General program output is not yet displayed in a dedicated execution-output window.
- **Runtime error navigation:** Some runtime errors do not provide precise source locations, so navigation is not always possible.
- **Basic window management:** The console, test-results window, and error window can be managed separately, but their layout is not fully coordinated in every scenario.
- **Fixed terminal number:** The interactive console currently uses ToggleTerm terminal number `99`.
- **Limited language awareness:** Execution behavior is not yet selected automatically based on the Racket language declaration.

## Related Project

### [racket-lang.nvim](https://github.com/aidil-sekandar/racket-lang.nvim)

A separate Neovim plugin that provides a DrRacket-inspired language selector for Racket source files.

It supports standard Racket languages and the HtDP teaching languages.

`racket-lang.nvim` and `racket-repl.nvim` are designed to complement each other, but neither plugin requires the other.

## License

Distributed under the MIT License. See [LICENSE](LICENSE) for details.

