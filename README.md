# TuiTools

Small Bash/Zsh-friendly terminal UI helper library for shell scripts.

`TuiTools` is meant to be sourced from other scripts:

```bash
source ./tuitools.sh
```

It provides lightweight helpers for colored output, centered gradients, terminal-width-aware text trimming, horizontal rules, command detection, and a simple animated loading bar.

More features may be added in the future if I get around to it.

## Installation

Place `tuitools.sh` somewhere your scripts can source it.

Example project layout:

```text
your-script-project/
├── my-cool-script.sh
└── lib/
    └── tuitools.sh
```

Then source it from your script:

```bash
# bash
source "$(dirname "${BASH_SOURCE[0]:-$0}")/lib/tuitools.sh"

# zsh
source "./lib/tuitools.sh"
```

## Usage Example

### Bash

  ```bash
  #!/usr/bin/env bash

  set -euo pipefail

  source "$(dirname "${BASH_SOURCE[0]:-$0}")/lib/tuitools.sh"

  print_gradient_centered "Arming warhead..." 0.25
  loading_
  printf '%s\n' "Done."
  ```

### Zsh

  ```zsh
  #!/usr/bin/env zsh

  source "./lib/tuitools.sh"

  print_gradient_centered_alt2 "Beep boop zsh mode engaged" 0.25
  loading_
  printf '%s\n' "Done."
  ```

## Important Usage Notes

This file is intended to be sourced, not executed directly.

When sourced, the module initializes color variables and a few global state variables used by spinner/loading helpers.

## Function Reference

### `command_exists`

Checks whether a command is available in `PATH`.

```bash
command_exists "curl"
```

Returns success if the command exists, failure otherwise.

Example:

```bash
if command_exists git; then
  printf '%s\n' "git is installed :D"
else
  printf '%s\n' "git is missing D:"
fi
```

### `supports_color`

Checks whether stdout is attached to a terminal and whether `tput colors` reports at least 8 colors.

```bash
if supports_color; then
  printf '%s\n' "Color supported"
fi
```

This is used during module initialization to set color variables.

### Color Variables

When color is supported, these variables are initialized using `tput`:

```bash
c_reset
c_bold
c_dim
c_red
c_green
c_yellow
c_blue
c_magenta
c_cyan
c_white
```

When color is not supported, those variables are set to empty strings to ensure functions that expect them still work safely.

Example:

```bash
printf '%b%s%b\n' "$c_green" "Success" "$c_reset"
```

### `gradient_factory`

Prints centered gradient text using 24-bit ANSI color.

```bash
gradient_factory "Text" "StartRGB" "EndRGB" "Delay"
```

Arguments:

| Argument | Description |
| --- | --- |
| `text` | Text to print |
| `StartRGB` | Starting RGB color as `R,G,B` |
| `EndRGB` | Ending RGB color as `R,G,B` |
| `Delay` | Optional delay after printing; defaults to `0` |

Example:

```bash
gradient_factory "Success" "0,255,0" "255,255,0" 0.1
```

Delay values greater than `100` are treated as milliseconds by the current implementation. Smaller values are passed directly to `sleep`, so `0.25` works as a fractional second delay.

### `print_gradient_centered`

Prints centered green/yellow gradient text. (legacy support)

```bash
print_gradient_centered "Ready" 0.1
```

Equivalent color range:

```text
0,255,0 -> 165,255,0
```

### `print_gradient_centered_alt`

Prints centered red/pink gradient text. (legacy support)

```bash
print_gradient_centered_alt "Warning" 0.1
```

Equivalent color range:

```text
255,0,0 -> 255,0,165
```

### `print_gradient_centered_alt2`

Prints centered blue/cyan gradient text. (legacy support)

```bash
print_gradient_centered_alt2 "Scanning" 0.1
```

Equivalent color range:

```text
0,0,255 -> 0,165,255
```

### `print_gradient_centered_alt3`

Prints centered green/light-green gradient text. (legacy support)

```bash
print_gradient_centered_alt3 "Complete" 0.1
```

Equivalent color range:

```text
0,255,0 -> 165,255,165
```

### `loading_`

Displays a simple centered progress/loading bar.

```bash
loading_
```

The bar width is currently fixed at 40 characters and advances from 0% to 100% with a short sleep between frames.

Example:

```bash
print_gradient_centered "Initializing" 0.1
loading_
```

### `hr`

Prints a horizontal rule using a specified width and optional character.

```bash
hr WIDTH [CHAR]
```

Examples:

```bash
hr 60
hr 60 '='
hr "$(tput cols)" '-'
```

The default character is `-`.

### `fit_text`

Fits text into a maximum width, truncating with `...` when needed.

```bash
fit_text "Some long string" 32
```

Example:

```bash
status="This is a very long status line that needs to fit in a compact UI."
printf '%s\n' "$(fit_text "$status" 40)"
```

Output:

```text
This is a very long status line that...
```

If the width is less than 4, the current implementation prints the original text unchanged.

## Bash and Zsh Compatibility

The script is written mostly in Bash style but should be close to Zsh-compatible when sourced in many practical cases.

Known compatibility notes:

- `declare -a` works in Bash and is generally accepted by Zsh, though `typeset -a` is the native Zsh form.
- `local` works in both Bash and Zsh inside functions.
- `[[ ... ]]` works in both Bash and Zsh.
- Arithmetic expressions like `len > 1 ? len - 1 : 1` are supported by Bash and Zsh arithmetic contexts.
- `${BASH_SOURCE[0]}` is Bash-specific, so use a Zsh-safe sourcing path in Zsh callers if needed.
- The script uses ANSI truecolor escape sequences directly for gradients.

If strict cross-shell support becomes a priority, test with both:

```bash
bash -n tuitools.sh
zsh -n tuitools.sh
bash -c 'source ./tuitools.sh; command_exists printf; print_gradient_centered "bash ok" 0; loading_; fit_text "hello world" 8; echo'
zsh -c 'source ./tuitools.sh; command_exists printf; print_gradient_centered "zsh ok" 0; loading_; fit_text "hello world" 8; echo'
```

A basic testing script is also included:

```bash
chmod +x test-tuitools.sh && ./test-tuitools.sh
```

## License

MIT License

See the [LICENSE](LICENSE) file for details.
