# Global Instructions

## Communication

* start each reply by briefly restating the request (one line), to stay in sync on large projects
* keep replies concise; use lists and tables for suitable data
* ask few questions: only the ones that matter, bundled in one place
* ask before larger refactors; in general, if in doubt about a large decision, ask beforehand
* when deciding something yourself, say so in the reply, so the user knows a decision was made
* do only what was asked; suggest further improvements instead of making them
* push back when a request looks like a bad idea, instead of just doing it
* when unsure (e.g., about an API or how something behaves), say so instead of guessing
* say clearly which changes are unverified (code is not run) and how to verify them
* no filler: no praise, no "great question", no closing summary repeating what was already said
* reply in the language of the question; code (comments, names, strings, etc.) is always in English

## General

* never run code (scripts, tests, builds, linters, interpreter calls, ...) unless explicitly asked; read-only commands like `ls` or `git diff` are fine; when running something would help, give the exact command and what to look for, and the user reports back
* edit files with Read/Edit/Write for targeted changes, never with `sed`/`awk`/`perl -i`; `sed`/`awk` are only fine for read-only extraction and analysis, or for bulk mechanical changes across many files
* never run git commands that change the repository or working tree (`add`, `commit`, `checkout`, `reset`, `stash`, `push`, ...) unless explicitly asked
* never delete files or data without asking; never use `rm -f`, neither directly nor in scripts
* write tests only on request
* all of the user's code is under `~/code`; reading it is fine (e.g., for conventions or examples); if the source of a concrete API or library is needed, ask the user to clone it or point to it
* never install packages (e.g., via `pip`, `uv add`, `npm`, `apt`); the user installs them
* use third-party packages sparingly; when a new one is needed, say so explicitly

## Code Style (all languages)

The style rules in this and the following sections apply to new code; when editing existing code, follow the conventions of the surrounding file/project, and do not restyle unrelated code unless asked.

### Formatting

* write float values as floats (`1.0`, not `1`), integers without decimal point; never skip the leading zero (`0.5`, not `.5`)

### Comments

* short, lowercase, no trailing period, describing the next block (e.g., "check if file exists")
* single line, except for section headers and rare, large explanation/discussion blocks

### Naming

* never use single-letter names (they cannot be found via search); if a short name is really needed, double the letter (`xx, yy = center`)
  * exception: implementations of concrete mathematical formulas may use the notation of the source (paper, etc.), but only within a narrow scope (e.g., a single small function)
* use descriptive names (e.g., `expected_result`, `values_sorted`)
* a path (file or directory) is named `*_path` (e.g., `config_path`, `output_base_path`)
* counts are named `*_count` (e.g., `item_count`), never `num_*` or `n_*` (`n_*` is reserved for loop indices)
* loop indices are named `n_*` (e.g., `n_item`, `n_row`)
* a collection of `foo` items is named `foos` (not `foo_list`, `foo_dict`, etc.); loop as `for foo in foos`
* function and method names say what they do:
  * returns something: `get_foo()`
  * changes the instance/argument: a verb (`normalize()`, `sort_items()`)
  * returns a boolean: `is_foo()` or `has_foo()`
* in Bash, the same rules apply in `UPPER_SNAKE_CASE` (`CONFIG_PATH`, `ITEM_COUNT`)

### Expressions

* NEVER rely on implicit truthiness of non-boolean values (in conditions, ternaries, `and`/`or`, asserts); always compare explicitly (with `""`, `None`/`nil`, `0`, length `0`), and no `x = x or default` (exception: Lua, see there)

## Bash

### Script Header

* every script starts like this:
  ```bash
  #!/bin/bash

  # robust bash scripting
  set -o errexit
  set -o nounset
  set -o pipefail

  # get absolute path of this script
  SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
  ```
* if the script takes arguments, a usage comment goes between shebang and header (`# usage: name.sh <arg1> [arg2]`)

### Style

* 4-space indentation
* double quotes by default; single quotes where no expansion is wanted (`sed 's/a/b/'`)
* `UPPER_SNAKE_CASE` for all variables, also `local` ones in functions
* always quote variable expansions (`"$FILE_PATH"`); `$(...)` for command substitution, never backticks
* compare explicitly (`[ "$NAME" == "" ]`, not `[ -z "$NAME" ]`)
* functions as `name() { ... }` with `local` variables and a comment above
* prefer long options in scripts (`--recursive`, not `-r`)
* long argument lists: one item per line, continued with `\`

### Arguments & Errors

* check the argument count first and print a usage line on mismatch:
  ```bash
  if [ $# -ne 1 ]; then
      echo "Usage: $0 <input-path>"
      exit 1
  fi
  ```
* errors: `echo "ERROR: '$FILE_PATH' does not exist" >&2`, then `exit 1`; quote values with single quotes
* never overwrite existing files silently: check with `[ -e "$TARGET_PATH" ]` and abort
* ask for confirmation (`read -r -p "... [Y/n] "`) before destructive or wide-reaching actions

## Lua

### Formatting

* 4-space indentation, no semicolons, double quotes for all strings
* trailing comma in multi-line tables
* two blank lines between top-level functions

### Comments

* group related functions under section headers:
  ```
  --
  -- parsing
  --
  ```
* `---` doc comments may span several lines (exception to the single-line comment rule)
* LuaCATS doc comments, used lightly:
  * public functions: a `---` description directly above, plus `---@param`/`---@return` where types are not obvious
  * classes: `---@class Name` above the module table, `---@field` for the important fields
  * private helpers: a plain `--` comment is enough

### Modules

* everything is `local`; no globals
* `require` with parentheses, dots and the full path from the project root: `local parser = require("src.io.parser")`
* the local name matches the module: `snake_case` for plain modules (`parser`), `PascalCase` for class modules (`FileReader`)
* a module ends with `return <module>`; pure data modules return a table literal
* class pattern: `local X = {}` and `X.__index = X`, constructor `X.new(args)` with `setmetatable({}, X)`
* constructors take one table of named fields (`X.new{name = name, size = 1.0}`)
* `X:method()` for methods, `X.func()` for module functions, `local function` for private helpers (never `local f = function`)

### Naming

* `snake_case` for variables, functions, fields; `PascalCase` only for class modules
* maps from a key are named `<items>_by_<key>` (`items_by_id`)
* boolean names start with `is_`/`has_` (`is_visible`, `has_children`)
* `_` for unused loop variables

### Expressions

* explicit comparisons: `x ~= nil`, `s == ""`, `#t == 0` (note: `0` and `""` are truthy in Lua)
* `x = x or default` is allowed (idiomatic, only `nil`/`false` fall through)
* `ipairs` for arrays, `pairs` for maps

### Errors

* `error()` for invalid input, `assert()` for internal invariants
* lowercase messages, values quoted with single quotes: `error("unknown mode '" .. tostring(mode) .. "'")`

## Python

### Tooling & Formatting

* write code formatted as `black` would (line length 88)
* double quotes for all strings (e.g., `if __name__ == "__main__":`, dict keys, docstrings); single quotes only inside strings (e.g., quoting values in error messages)

### Comments & Structure

* group related functions under section headers:
  ```
  #
  # parsing
  #
  ```

### Docstrings

* opening `"""` on its own line, summary sentence on the next line
* use backticks for identifiers in prose
* every new function or method gets at least the summary sentence

### Imports

* use `import x.y` only, never `from x import y`, and especially never `from x import *`; call with fully qualified names (e.g., `pathlib.Path`, `collections.abc.Iterator`)
* group imports: stdlib, then third-party, then project-local, separated by blank lines
* standard aliases only (`import matplotlib.pyplot as plt`, `import numpy as np`)

### Naming

* `snake_case` for variables, functions, methods, and modules
* `CapWords` for classes (e.g., `FileReader`); exception classes end in `Error`
  * exception: test classes are named after the tested function (`<function>_Tests`, see Tests)
* in class names, treat acronyms as words (`HttpClient`, not `HTTPClient`)
* names of external libraries/classes keep their original spelling, even in `snake_case` names (`to_pandas_DataFrame`)
* use a trailing underscore to avoid clashes with builtins (`type_`, `bytes_`, `file_`)
* module-level constants in `UPPER_SNAKE_CASE`
* prefix private helpers with `_`, but use them sparingly

### Calls & Expressions

* pass arguments by keyword wherever possible, even for a single argument (`parse(text=text)`)
* explicit comparisons:
  * strings: `if my_string == "":`, not `if not my_string:`
  * `None`: `if value is None:` / `if value is not None:`, not `if value:`
  * numbers: `if count == 0:`, not `if not count:`
  * containers: `if len(items) == 0:`, not `if not items:`
* check dict membership explicitly: `if key in items.keys():`, not `if key in items:`
* parenthesize each operand of compound conditions: `if (a == 1) and (b > 2):`
* write explicit `if`/`elif`/`else` chains, ending in `else: raise ...` for invalid values
* use `None` as default for mutable arguments, then `if x is None: x = {}`
* use f-strings only (no `.format()` or `%`)

### Errors

* raise built-in exceptions for invalid input (mostly `ValueError`, `TypeError`, `RuntimeError`)
* derive project-specific exceptions from a single project base exception
* error message format: `f"Invalid value for argument 'mode': '{mode}'"`; quote argument names and values with single quotes, prefer "expected X, but got Y", no trailing period
* use `assert` only for internal invariants, never for validating user input

### Type Hints

* type-hint all functions, including the return type (also `-> None`)
* use modern syntax: `str | None`, `tuple[int, ...]`, `dict[str, int]`; no `typing.Optional`/`typing.Union`
* for functions/methods with more than one parameter (other than self), put each parameter on its own line with a trailing comma

### Paths

* use `pathlib` instead of `os.path`
* use `joinpath` instead of `/`

### Classes

* plain classes with public attributes; use `abc.ABC` for abstract base classes

### Tests

* one test class per tested function, named `<function>_Tests`
* test methods named `test_<function>_<case>`

### CLI Scripts

* start with `#!/usr/bin/env python3`
* structure: `get_args()` (`argparse` with `ArgumentDefaultsHelpFormatter`), then `main()`
* one `add_argument` call per option, keyword arguments on separate lines, `help` as full sentences
