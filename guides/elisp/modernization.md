---
paths: "**/*.el, **/Eask"
---

# Emacs Lisp: versions

`Package-Requires` names the floor. package-lint reports a newer function, but not the forms marked "silent": they pass the gate and fail on the floor, so run the compiler and the tests on both ends. Take a newer function from the package `compat` in the version of that Emacs, `(compat "31.1")`, which package-lint does not check, and one whose arguments changed through its `compat-call`, `(compat-call sort xs :key #'car)`: `(require 'compat)` alone leaves the old one in place. Copy no shim.

| Since | New | Silent |
|---|---|---|
| 30.1 | `sort` with `:key`, `:lessp`, or without a predicate; `handler-bind`, `static-if`, `value<`; `json-parse-string` in every build | `(sort xs)`, `(sort xs :key #'car)`, `(pred (> _ 5))`, `(derived-mode-p '(a b))` |
| 31.1 | `take-while`, `hash-table-contains-p`, `oddp`, `checkdoc-batch` | `incf`, `plusp`, `(signal err)`; `string-pad`, `string-limit`, `string-fill`, `string-chop-newline` and `replace-region-contents` without `(require 'subr-x)`, the last also with a string instead of a function |

- From 30.1 on log a failure with `handler-bind`, which runs before the stack is gone.
- One backquote matches at any depth, `` `(invoice (:id ,id)) ``.
