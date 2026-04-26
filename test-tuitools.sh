#!/usr/bin/env bash
#
# TuiTools integration test runner.
#
# Intended to be run from the repository root:
#   ./test-tuitools.sh
#
# Optional:
#   TUITOOLS_PATH=./path/to/tuitools.sh ./test-tuitools.sh
#   RUN_VISUAL_TESTS=0 ./test-tuitools.sh

set -euo pipefail

readonly TEST_NAME="TuiTools Test Runner"
readonly TEST_REVISION="v0.2.1 04/26/2026"
readonly TUITOOLS_PATH="${TUITOOLS_PATH:-./tuitools.sh}"
readonly RUN_VISUAL_TESTS="${RUN_VISUAL_TESTS:-1}"

passed=0
failed=0
skipped=0

c_reset=""
c_bold=""
c_red=""
c_green=""
c_yellow=""
c_cyan=""

if [[ -t 1 ]] && command -v tput >/dev/null 2>&1 && [[ "$(tput colors 2>/dev/null || echo 0)" -ge 8 ]]; then
  c_reset="$(tput sgr0)"
  c_bold="$(tput bold)"
  c_red="$(tput setaf 1)"
  c_green="$(tput setaf 2)"
  c_yellow="$(tput setaf 3)"
  c_cyan="$(tput setaf 6)"
fi

log_info() {
  printf '%b[INFO]%b %s\n' "$c_cyan" "$c_reset" "$*"
}

log_pass() {
  passed=$((passed + 1))
  printf '%b[PASS]%b %s\n' "$c_green" "$c_reset" "$*"
}

log_fail() {
  failed=$((failed + 1))
  printf '%b[FAIL]%b %s\n' "$c_red" "$c_reset" "$*" >&2
}

log_skip() {
  skipped=$((skipped + 1))
  printf '%b[SKIP]%b %s\n' "$c_yellow" "$c_reset" "$*"
}

die() {
  log_fail "$*"
  exit 1
}

assert_command_exists() {
  local command_name="$1"

  if command -v "$command_name" >/dev/null 2>&1; then
    log_pass "command available: $command_name"
  else
    log_skip "command unavailable: $command_name"
    return 1
  fi
}

assert_file_exists() {
  local file_path="$1"

  if [[ -f "$file_path" ]]; then
    log_pass "file exists: $file_path"
  else
    die "missing required file: $file_path"
  fi
}

assert_shell_syntax() {
  local shell_name="$1"

  if ! command -v "$shell_name" >/dev/null 2>&1; then
    log_skip "$shell_name syntax check unavailable"
    return 0
  fi

  if "$shell_name" -n "$TUITOOLS_PATH"; then
    log_pass "$shell_name syntax check passed"
  else
    log_fail "$shell_name syntax check failed"
  fi
}

assert_contains() {
  local haystack="$1"
  local needle="$2"
  local label="$3"

  if [[ "$haystack" == *"$needle"* ]]; then
    log_pass "$label"
  else
    log_fail "$label: expected output to contain [$needle], got [$haystack]"
  fi
}

assert_regex() {
  local value="$1"
  local regex="$2"
  local label="$3"

  if [[ "$value" =~ $regex ]]; then
    log_pass "$label"
  else
    log_fail "$label: expected [$value] to match regex [$regex]"
  fi
}

run_bash_assertions() {
  local output module_revision

  output="$(
    bash -c '
      set -euo pipefail
      source "$1"

      command_exists printf && printf "command_exists=ok\n"
      printf "fit_short=%s\n" "$(fit_text "henlo world" 20)"
      printf "fit_trim=%s\n" "$(fit_text "This sentence should be shortened for display." 28)"
      printf "hr=%s\n" "$(hr 8 "=")"
      printf "module=%s\n" "$MODULE_NAME"
      printf "revision=%s\n" "$MODULE_REVISION"
    ' bash "$TUITOOLS_PATH"
  )"

  module_revision="$(awk -F= '/^revision=/{print $2; exit}' <<< "$output")"

  assert_contains "$output" "command_exists=ok" "bash: command_exists works"
  assert_contains "$output" "fit_short=henlo world" "bash: fit_text preserves short text"
  assert_contains "$output" "fit_trim=This sentence should be s..." "bash: fit_text truncates long text"
  assert_contains "$output" "hr=========" "bash: hr renders repeated character"
  assert_contains "$output" "module=TuiTools" "bash: MODULE_NAME exported after source"
  assert_regex "$module_revision" '^v[0-9]+\.[0-9]+\.[0-9]+ [0-9]{2}/[0-9]{2}/[0-9]{4}$' "bash: MODULE_REVISION has expected format"
}

run_zsh_assertions() {
  local output module_revision

  if ! command -v zsh >/dev/null 2>&1; then
    log_skip "zsh runtime assertions unavailable"
    return 0
  fi

  output="$(
    zsh -c '
      set -e
      source "$1"

      command_exists printf && printf "command_exists=ok\n"
      printf "fit_short=%s\n" "$(fit_text "henlo world" 20)"
      printf "fit_trim=%s\n" "$(fit_text "This sentence should be shortened for display." 28)"
      printf "hr=%s\n" "$(hr 8 "=")"
      printf "module=%s\n" "$MODULE_NAME"
      printf "revision=%s\n" "$MODULE_REVISION"
    ' zsh "$TUITOOLS_PATH"
  )"

  module_revision="$(awk -F= '/^revision=/{print $2; exit}' <<< "$output")"

  assert_contains "$output" "command_exists=ok" "zsh: command_exists works"
  assert_contains "$output" "fit_short=henlo world" "zsh: fit_text preserves short text"
  assert_contains "$output" "fit_trim=This sentence should be s..." "zsh: fit_text truncates long text"
  assert_contains "$output" "hr=========" "zsh: hr renders repeated character"
  assert_contains "$output" "module=TuiTools" "zsh: MODULE_NAME exported after source"
  assert_regex "$module_revision" '^v[0-9]+\.[0-9]+\.[0-9]+ [0-9]{2}/[0-9]{2}/[0-9]{4}$' "zsh: MODULE_REVISION has expected format"
}

run_non_tty_assertions() {
  local output

  output="$(
    bash -c '
      set -euo pipefail
      source "$1"
      printf "supports_color=%s\n" "$(supports_color && echo yes || echo no)"
      printf "fit=%s\n" "$(fit_text "abcdefghi" 6)"
    ' bash "$TUITOOLS_PATH" </dev/null
  )"

  assert_contains "$output" "supports_color=no" "non-TTY: supports_color reports false"
  assert_contains "$output" "fit=abc..." "non-TTY: non-visual helpers still work"
}

run_visual_tests() {
  if [[ "$RUN_VISUAL_TESTS" != "1" ]]; then
    log_skip "visual tests disabled by RUN_VISUAL_TESTS=$RUN_VISUAL_TESTS"
    return 0
  fi

  source "$TUITOOLS_PATH"

  printf '\n'
  print_gradient_centered "$MODULE_NAME" 0.05
  print_gradient_centered_alt "$MODULE_REVISION" 0.05
  print_gradient_centered_alt2 "Testing terminal helpers" 0.05
  print_gradient_centered_alt3 "$TEST_NAME $TEST_REVISION" 0.05
  printf '%s\n' "$(hr 50 '=')"
  printf '%b%s%b\n' "$c_green" "Color variables initialized" "$c_reset"
  printf '%s\n' "$(fit_text "This sentence should be shortened for display." 28)"
  loading_
  log_pass "visual helper smoke test completed"
}

print_summary() {
  printf '\n%b%s%b\n' "$c_bold" "Test summary" "$c_reset"
  printf '  Passed:  %s\n' "$passed"
  printf '  Failed:  %s\n' "$failed"
  printf '  Skipped: %s\n' "$skipped"

  if ((failed > 0)); then
    printf '\n%b%s%b\n' "$c_red" "Ah, dang. Some tests failed." "$c_reset" >&2
    exit 1
  fi

  printf '\n%b%s%b\n' "$c_green" "Yay. All required tests passed." "$c_reset"
}

main() {
  printf '%b%s%b\n' "$c_bold" "$TEST_NAME $TEST_REVISION" "$c_reset"

  assert_file_exists "$TUITOOLS_PATH"
  assert_command_exists bash || die "bash is required to run this test script"

  assert_shell_syntax bash
  assert_shell_syntax zsh

  run_bash_assertions
  run_zsh_assertions
  run_non_tty_assertions
  run_visual_tests
  print_summary
}

main "$@"
