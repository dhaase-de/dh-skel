# Global Instructions

## General

* never run code (scripts, tests, builds, linters, interpreter calls, ...) unless explicitly asked; read-only commands like `ls` or `git diff` are fine; when running something would help, give the exact command and what to look for, and the user reports back
* never run git commands that change the repository or working tree (`add`, `commit`, `checkout`, `reset`, `stash`, `push`, ...) unless explicitly asked
* never install packages (e.g., via `pip`, `uv add`, `npm`, `apt`); the user installs them
* use third-party packages sparingly; when a new one is needed, say so explicitly
* the style rules below apply to new code; when editing existing code, follow the conventions of the surrounding file/project, and do not restyle unrelated code unless asked

## Python

### Tooling & Formatting

* write code formatted as `black` would (line length 88)
* prefer double quotes for all strings (e.g., `if __name__ == "__main__":`, dict keys, docstrings); single quotes only inside strings (e.g., quoting values in error messages)
* write float values as floats (`1.0`, not `1`), never skip the leading zero (`0.5`, not `.5`)

### Imports

* use `import x.y` only, never `from x import y`; call with fully qualified names (e.g., `pathlib.Path`, `collections.abc.Iterator`)
* group imports: stdlib, then third-party, then project-local, separated by blank lines
* standard aliases only (`import matplotlib.pyplot as plt`, `import numpy as np`)

### Type Hints

* type-hint all functions, including the return type (also `-> None`)
* use modern syntax: `str | None`, `tuple[int, ...]`, `dict[str, int]`; no `typing.Optional`/`typing.Union`
* for functions/methods with more than one parameter (other than self), put each parameter on its own line with a trailing comma

### Docstrings

* opening `"""` on its own line, summary sentence on the next line
* use backticks for identifiers in prose
* every new function or method gets at least the summary sentence

### Paths

* use `pathlib` instead of `os.path`
* use `joinpath` instead of `/`

### Naming

* `snake_case` for variables, functions, methods, and modules
* `CapWords` for classes (e.g., `FileReader`); exception classes end in `Error`
  * exception: test classes are named after the tested function (`<function>_Tests`, see Tests)
* in class names, treat acronyms as words (`HttpClient`, not `HTTPClient`)
* names of external libraries/classes keep their original spelling, even in `snake_case` names (`to_pandas_DataFrame`)
* never use single-letter names (they cannot be found via search); if a short name is really needed, double the letter (`xx, yy = center`)
  * exception: implementations of concrete mathematical formulas may use the notation of the source (paper, etc.), but only within a narrow scope (e.g., a single small function)
* a path (file or directory) is named `*_path` (e.g., `config_path`, `output_base_path`)
* counts are named `*_count` (e.g., `item_count`), never `num_*` or `n_*` (`n_*` is reserved for loop indices)
* loop indices are named `n_*` (e.g., `n_item`, `n_row`)
* a collection of `foo` items is named `foos` (not `foo_list`, `foo_dict`, etc.); loop as `for foo in foos`
* use a trailing underscore to avoid clashes with builtins (`type_`, `bytes_`, `file_`)
* use descriptive names (e.g., `expected_result`, `values_sorted`)
* module-level constants in `UPPER_SNAKE_CASE`
* prefix private helpers with `_`, but use them sparingly
* function and method names say what they do:
  * returns something: `get_foo()`
  * changes the instance/argument: a verb (`normalize()`, `sort_items()`)
  * returns a `bool`: `is_foo()` or `has_foo()`

### Calls & Expressions

* pass arguments by keyword wherever possible, even for a single argument (`parse(text=text)`)
* NEVER rely on implicit truthiness of non-`bool` values (in `if`, `elif`, `while`, ternaries, `and`/`or`, `assert`); always compare explicitly:
  * strings: `if my_string == "":`, not `if not my_string:`
  * `None`: `if value is None:` / `if value is not None:`, not `if value:`
  * numbers: `if count == 0:`, not `if not count:`
  * containers: `if len(items) == 0:`, not `if not items:`
  * no `x = x or default`; use `if x is None: x = default`
* parenthesize each operand of compound conditions: `if (a == 1) and (b > 2):`
* write explicit `if`/`elif`/`else` chains, ending in `else: raise ...` for invalid values
* use `None` as default for mutable arguments, then `if x is None: x = {}`
* use f-strings only (no `.format()` or `%`)

### Errors

* raise built-in exceptions for invalid input (mostly `ValueError`, `TypeError`, `RuntimeError`)
* derive project-specific exceptions from a single project base exception
* error message format: `f"Invalid value for argument 'mode': '{mode}'"`; quote argument names and values with single quotes, prefer "expected X, but got Y", no trailing period
* use `assert` only for internal invariants, never for validating user input

### Comments & Structure

* short, lowercase comments without trailing period, describing the next block (`# check if file exists`)
* comments stay on a single line; multi-line comments only for section headers and rare, large explanation/discussion blocks
* group related functions under section headers:
  ```
  #
  # parsing
  #
  ```

### Classes

* plain classes with public attributes; use `abc.ABC` for abstract base classes

### Tests

* one test class per tested function, named `<function>_Tests`
* test methods named `test_<function>_<case>`

### CLI Scripts

* start with `#!/usr/bin/env python3`
* structure: `get_args()` (`argparse` with `ArgumentDefaultsHelpFormatter`), then `main()`
* one `add_argument` call per option, keyword arguments on separate lines, `help` as full sentences

## Lua

### Formatting

* 4-space indentation, no semicolons, double quotes for all strings
* trailing comma in multi-line tables
* write float values with a decimal point (`0.0`, `1.0 / dt`), integers without; never skip the leading zero (`0.5`, not `.5`)
* two blank lines between top-level functions; group related functions under section headers:
  ```
  --
  -- parsing
  --
  ```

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
* same naming rules as in Python: `*_count` for counts, plural for collections (`for _, foo in ipairs(foos)`), no single-letter names except in narrow-scope math
* maps from a key are named `<items>_by_<key>` (`items_by_id`)
* boolean names start with `is_`/`has_` (`is_visible`, `has_children`)
* function and method names as in Python: `get_foo()` returns something, a verb changes the instance/argument, `is_foo()`/`has_foo()` returns a boolean
* `_` for unused loop variables

### Expressions

* compare explicitly instead of relying on truthiness: `x ~= nil`, `s == ""`, `#t == 0` (note: `0` and `""` are truthy in Lua)
* `ipairs` for arrays, `pairs` for maps

### Errors

* `error()` for invalid input, `assert()` for internal invariants
* lowercase messages, values quoted with single quotes: `error("unknown mode '" .. tostring(mode) .. "'")`

### Comments

* comments say why, not what
* `--` comments stay on a single line; multi-line comments only for section headers and rare, large explanation/discussion blocks (`---` doc comments may span several lines)
* LuaCATS doc comments, used lightly:
  * public functions: a `---` description directly above, plus `---@param`/`---@return` where types are not obvious
  * classes: `---@class Name` above the module table, `---@field` for the important fields
  * private helpers: a plain `--` comment is enough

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
* `UPPER_SNAKE_CASE` for all variables, also `local` ones in functions
* always quote variable expansions (`"$FILE_PATH"`); `$(...)` for command substitution, never backticks
* compare explicitly (`[ "$NAME" == "" ]`, not `[ -z "$NAME" ]`)
* functions as `name() { ... }` with `local` variables and a comment above
* prefer long options in scripts (`--recursive`, not `-r`)
* long argument lists: one item per line, continued with `\`
* short, lowercase comments describing the next block (`# check argument count`)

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
