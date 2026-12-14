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

### Imports

* use `import x.y` only, never `from x import y`; call with fully qualified names (e.g., `pathlib.Path`, `collections.abc.Iterator`)
* group imports: stdlib, then third-party, then project-local, separated by blank lines
* standard aliases only (`import matplotlib.pyplot as plt`, `import numpy as np`)

### Type Hints

* type-hint all functions, including the return type (also `-> None`)
* use modern syntax: `str | None`, `tuple[int, ...]`, `list[np.ndarray]`; no `typing.Optional`/`typing.Union`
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
* `CapWords` for classes (e.g., `ContourFinder`); exception classes end in `Error`
  * exception: test classes are named after the tested function (`<function>_Tests`, see Tests)
* in class names, treat acronyms as words (`PcaTextureModel`, not `PCATextureModel`)
* names of external libraries/classes keep their original spelling, even in `snake_case` names (`to_PySide6_QPixmap`)
* never use single-letter names (they cannot be found via search); if a short name is really needed, double the letter (`xx, yy = center`)
  * exception: implementations of concrete mathematical formulas may use the notation of the source (paper, etc.), but only within a narrow scope (e.g., a single small function)
* a path (file or directory) is named `*_path` (e.g., `image_path`, `output_base_path`)
* counts are named `*_count` (e.g., `image_count`), never `num_*` or `n_*` (`n_*` is reserved for loop indices)
* loop indices are named `n_*` (e.g., `n_image`, `n_row`)
* a collection of `foo` items is named `foos` (not `foo_list`, `foo_dict`, etc.); loop as `for foo in foos`
* use a trailing underscore to avoid clashes with builtins (`type_`, `bytes_`, `file_`)
* use descriptive names (e.g., `expected_result`, `image_clipped`)
* module-level constants in `UPPER_SNAKE_CASE`
* prefix private helpers with `_`, but use them sparingly

### Calls & Expressions

* pass arguments by keyword wherever possible, even for a single argument (`is_gray(image=image)`)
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
* group related functions under section headers:
  ```
  #
  # type-related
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
