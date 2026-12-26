---
paths: "**/*.el, **/Eask"
---

# Emacs Lisp Style Guide

Put the four rules before everything else here, before the style of existing code and convenience. They hold for the code the task touches; name what breaks them elsewhere and leave it. Where one does not seem to fit, decide yourself, stay as close to it as the case allows, and say so in your report.

Read [processes](processes.md) before code that starts a program, a timer or a thread, and [versions](modernization.md) before you use a function newer than the floor in `Package-Requires`; new code supports Emacs 29.1. Check with `hk check --all`, without the elisp package with `eask lint LINTER --strict` for `package`, `checkdoc`, `declare`, `indent`, `regexps` and `keywords`, `eask compile --clean --strict` and `eask test ert test/*-test.el`. The gate leaves the tests uncompiled: run `eask compile --clean --strict test/*-test.el` too. Eask has `subr-x` and more loaded, which hides a missing `require`: compile once without it, `emacs -Q --batch -L . --eval '(setq byte-compile-error-on-warn t)' -f batch-byte-compile *.el`. Put `(setq load-prefer-newer t)` into `Eask`, or a later test run loads old bytecode.

## 1. Model the domain in types and functions

- Hold domain data in a `cl-defstruct` with the domain's words, not in a plist, alist or hash table; those stay at the boundary.
- Keep what a feature decides together, its core, which calls no adapter and no UI. A package of several files gives it one of its own, `parcel-pickup.el`; in a package of one file it comes first, since `package-install-file` copies one file only. Name a file for its subject, not `utils.el`.
- Mark a private name with `--`, and call no `other--name` of another package.
- Write no EIEIO class. Use `cl-defmethod` on structs only where another package adds a variant.

## 2. Make illegal states unrepresentable

- Give each state that has data of its own a struct with exactly this data, not a slot that may be nil. States that differ in name only share a struct with the stage as a symbol, and a step reads it with `pcase`. What all states have goes into one struct that the others `(:include …)`. The accessor is the only check of a type: it signals for another state. A `:type` checks nothing.
- Write every struct as below: `(:constructor nil)` removes `make-NAME`, the argument list lets the compiler count, and `:read-only t` stops `setf`. A constructor with keywords accepts a missing one as nil, and a misspelled one hangs `eask compile`: where a caller you do not own passes keywords, put a `cl-defun` with `&key` before `--create`.
- Return a refusal as a value. A result that carries one value is a tagged list, `(missing "INV-7")`, read by `pcase-exhaustive`; it becomes a struct when it carries more. Where a step must not run without another, such as a door that opens, let it take a value that only the first one makes.
- Branch over your own variants with `pcase-exhaustive`, with `(cl-struct NAME slot)` patterns. `pcase` returns nil when nothing matches, and no lint asks.
- Name two modes with symbols, `act` and `dry-run`, not with t and nil.
- Store no fact twice: compute a total from its lines. Count money in integer cents.
- Declare a decision `(declare (side-effect-free t))`: the compiler then reports a call whose value is dropped. It does not check the claim.

```elisp
(define-error 'parcel-error "Parcel error")
(define-error 'parcel-malformed "Malformed parcel" 'parcel-error)

(cl-defstruct (parcel-code
               (:constructor nil)
               (:constructor parcel-code--create (digits)))
  "A pickup code of six digits."
  (digits nil :read-only t))

(defun parcel-code-parse (text)
  "Return the `parcel-code' in TEXT or signal `parcel-malformed'."
  (let ((case-fold-search nil))
    (if (string-match-p "\\`[0-9]\\{6\\}\\'" text)
        (parcel-code--create text)
      (signal 'parcel-malformed (list :code text)))))

(defun parcel-collect (stored presented)
  "Return `parcel-opening' or `parcel-wrong-code' for STORED and PRESENTED."
  (declare (side-effect-free t))
  (if (equal (parcel-stored-code stored) presented)
      (parcel-opening--create stored)
    (parcel-wrong-code--create stored)))
```

## 3. Parse, don't validate

- Parse a plist, JSON object, buffer text or process output into a struct, or a single text or number into a checked one, before the core sees it, older and foreign formats in the same place. Check its slots nowhere again.
- Anchor a pattern that checks input with `` \\` `` and `\\'`: `^` and `$` match at every line. Bind `case-fold-search` to nil around it: matching ignores case by default.
- Check the text before `string-to-number`, which never fails: "abc" gives 0.
- Turn an outside word into a symbol through a `pcase` over the known words, never by `intern`.
- Pass `:null-object nil :false-object nil` to `json-parse-string`, unless the difference matters: `:null` and `:false` count as true. An empty object as a plist is nil, and arrays are vectors.
- `json-serialize` takes a vector for an array, writes nil as `{}`, and returns bytes from 30.1 on: do not encode them again, send them through `:coding 'utf-8-unix`.
- Check a date by formatting it back: `encode-time` takes month 13. Test for nil before `time-less-p`, which takes nil for now.
- Tell an absent key from a stored nil with `plist-member`. Give `plist-get` and `alist-get` `#'equal` for string keys.
- Read a foreign plist with `plist-get`: a backquoted pattern asks for its order of keys. `pcase-let*` does not test: from `(failed 3)` the pattern `` `(ok ,n) `` binds 3. Take apart with it only what your own code built.
- Store a plist, and read it with the parser, never a printed struct, which `read` builds past the constructor. Bind `print-length` and `print-level` to nil when you print it.

## 4. Functional core, imperative shell

- Hand a decision everything it reads: the time, the time zone, options, the text. It returns what to do, or what else it needs, `(missing "INV-7")`. No lint reports `(current-time)`, `(point)` or `(message …)` in a core.
- Pass it no function that loads or stores something: the shell loads, and calls again with more.
- A command parses its input, calls the core, and shows or carries out the result.
- Where one command writes more than one thing, return the whole plan before the first write. Ask only where the user wants to be asked, and read and plan again after the answer: timers and filters ran meanwhile.
- Let the write notice what changed meanwhile: `(write-region text nil file nil 'silent nil 'excl)` signals for a new file that exists already. A file you replace, read again directly before the decision, with no prompt, `sit-for` or `accept-process-output` between that read and the `rename-file`.
- Keep state in one owner, a `defvar-local` of the shell or a struct that is passed, not in a `defvar` that functions read. What all buffers share, such as the programs that run, sits in one private `defvar` that only the shell reads; what starts next is a decision over its value, and one that fails to start ends its own work only.
- Move existing code one decision at a time: what it reads becomes arguments, what it does a result.

## Errors

- Return a value for an outcome the caller has to handle; signal when the function cannot do what it promises. Return nil for one meaning only.
- Give the package one root condition, and a child only to a failure that a handler tells from the others. Put values into the data, `(signal 'parcel-missing (list id))`, no sentence. Signal `user-error` in commands only.
- Name the condition you expect. A handler for `error` also takes `void-function`, one for `t` also `quit`; `make-process` alone needs `error`, which it signals for a folder. Catch `file-missing` where the file is read, when no file is a legal case.
- Translate a low-level condition only where a caller handles yours, and keep it, `(list :file file :cause err)`: the message of `file-missing` is better than one of your own. After a cleanup signal it again with `(signal (car err) (cdr err))`.
- Use `ignore-errors` and `with-demoted-errors` only for work that nobody misses.
- Release in `unwind-protect`, and let no cleanup fail: its error replaces the first one.
- Print foreign text through a format, `(message "%s" text)`.
- Draw tokens from `(secure-hash 'sha256 'iv-auto 32)`, not from `random`.
- Keep a secret out of structs and conditions: `%S` prints every slot.

## Lists

- `sort` with a predicate, `delete`, `delete-dups`, `nreverse`, `nconc` and `mapcan` damage the list they get: use `seq-sort`, `seq-uniq` and `remove`. Use the value they return; the variable is not the result.
- Build with `list` what holds a value or will be changed: a change to a quoted list changes the program.
- Loop over a list, and walk a tree of unknown depth with a worklist: recursion ends at a depth of 1,600.
- Pass a function as `#'name`, and hook a named one, not a lambda.

## Buffers and files

- Take the buffer as an argument, and bind `default-directory`, `case-fold-search` and other variables a buffer can have as its own inside `with-current-buffer` or `with-temp-buffer`, not around it. For the whole text use `save-excursion`, `save-restriction` and `widen`.
- Read the match data directly after the search: any call can replace it. Test with `string-match-p`.
- Take text out with `buffer-substring-no-properties` and `match-string-no-properties`. Replace a stretch of text with `replace-region-contents`, which keeps point. Draw a list again the same way, put the text properties of each row on anew, and go back to the row by its id. `erase-buffer` sends the cursor of each window that shows another buffer for the moment to the top.
- Keep a place that must follow edits as a marker, and detach it with `(set-marker marker nil)`. Put edits that belong together into `atomic-change-group`.
- Make a file name from an outside word, such as an id, only when it equals its `file-name-nondirectory`, is not empty, `.` or `..` and does not begin with `~`. A path that the user wrote may lead into folders.
- Run a short program with `call-process` and test `(eql status 0)`: a killed one returns a text, and `shell-command-to-string` hides a failure. Pass a file name from outside through `expand-file-name`, since one that begins with `-` is an option. A long program needs `make-process`.
- Replace a file in one step:

```elisp
(defun parcel-write-file (file text &optional coding)
  "Replace the contents of FILE by TEXT in one step, in CODING or UTF-8."
  (let* ((target (file-truename file))
         (temp (make-temp-file (concat target "."))))
    (unwind-protect
        (let ((coding-system-for-write (or coding 'utf-8-unix))
              (write-region-inhibit-fsync nil))
          (write-region text nil temp nil 'silent)
          (set-file-modes temp (or (file-modes target)
                                   (logand #o666 (default-file-modes))))
          (rename-file temp target t))
      (when (file-exists-p temp) (delete-file temp)))))
```

Read it with `coding-system-for-read` bound to `utf-8` around `insert-file-contents`: otherwise one stray byte makes the whole file Latin-1, and the write garbles it. Pass `last-coding-system-used` of that read as CODING: a file with Windows line ends keeps them, and your code never sees them.

## Loading, modes and keys

- Loading a file changes nothing: no hook, key, timer or process at top level or under an autoload cookie. `auto-mode-alist` is the exception. Require an optional package in the command that needs it.
- Let a mode undo all it started, and add its cleanup to `kill-buffer-hook` and `change-major-mode-hook` locally: killing the buffer or another major mode ends a minor mode without running its body.

```elisp
(define-minor-mode parcel-watch-mode
  "Keep the parcels of this buffer up to date."
  :lighter " Parcel"
  (parcel-watch--stop)
  (if parcel-watch-mode
      (progn
        (add-hook 'kill-buffer-hook #'parcel-watch--stop nil t)
        (add-hook 'change-major-mode-hook #'parcel-watch--stop nil t)
        (setq parcel-watch--timer
              (run-at-time 60 60 #'parcel-watch--tick (current-buffer))))
    (remove-hook 'kill-buffer-hook #'parcel-watch--stop t)
    (remove-hook 'change-major-mode-hook #'parcel-watch--stop t)))
```

- Derive a list from `special-mode` and bind plain letters. In a buffer one types into, a major mode's keys go to `C-c` with a control character, a minor mode's to `C-c` with punctuation; `C-c` and a letter belong to the user.
- Advise no function of another package while an option or hook of it does the job.
- In a macro, bind with `cl-with-gensyms`, evaluate each argument once with `cl-once-only`, declare `indent` and `debug` where it takes a body, and leave the work to a function.

## Lints

- Fix the cause. Otherwise silence one warning for one symbol, `(with-suppressed-warnings ((obsolete f)) …)`, with a comment that says why the code is right. Declare nothing false to quiet package-lint: raise the floor, add `compat` or use the older form.

## Tests

- Test each branch of a decision, and each limit on it and on either side, as rows of one table under `ert-info`, with the expected value written out.
- Give `should-error` its `:type` and compare the condition it returns. Compare text properties with `equal-including-properties`.
- Take files and buffers from `ert-x`: `ert-with-temp-directory`, `ert-with-temp-file`, `ert-with-test-buffer`.
- Test the function behind a command, not the prompt: in batch a prompt reads stdin.
- Test a mode on and off, and its cleanup in a buffer from `generate-new-buffer`: `with-temp-buffer` runs no `kill-buffer-hook`.
- Pass a value instead of replacing a function. Use `cl-letf` on your adapter's own functions only: replacing a primitive writes into the user's `eln-cache`.
- Touch no file of the user. `emacs -Q` still has the user's `user-emacs-directory`: without Eask set `HOME` and `XDG_CONFIG_HOME` to a temporary directory.
- Keep a file of every released format and read each in a test.
- Run git without the caller's repository and settings:

```elisp
(defun parcel-test--git (directory &rest args)
  "Run git with ARGS in DIRECTORY, apart from any repository around the suite."
  (let ((default-directory directory)
        (process-environment
         (append (process-lines "git" "rev-parse" "--local-env-vars")
                 '("XDG_CONFIG_HOME=/dev/null" "GIT_CONFIG_GLOBAL=/dev/null"
                   "GIT_CONFIG_NOSYSTEM=1" "GIT_AUTHOR_NAME=Test"
                   "GIT_AUTHOR_EMAIL=test@example.invalid"
                   "GIT_AUTHOR_DATE=2026-01-01T00:00:00Z" "GIT_COMMITTER_NAME=Test"
                   "GIT_COMMITTER_EMAIL=test@example.invalid"
                   "GIT_COMMITTER_DATE=2026-01-01T00:00:00Z")
                 process-environment)))
    (apply #'process-lines "git" args)))
```

An entry without `=` unsets the variable.
