# Sources of the Emacs Lisp Rules

Look here when a rule is in doubt or about to change; writing Emacs Lisp does not need this page. Every line of the pages has a row, named by its opening words. A line without a published source says what it rests on. A probe ran on Emacs 31.1.50 in batch; what is said about 29.1 and 30.1 comes from their tagged sources.

- `elisp`, `cl`, `eieio` and `ert` with a name is a node of that manual, `news-30` the `NEWS` of a release under the heading named.
- Short names are resolved in [the last section](#names-of-the-sources), each with the revision that was read.

## Where the sources differ

| Source | Says | The pages |
| --- | --- | --- |
| agent-shell-contributing | alists inside too, because of `map.el` | a struct inside, an alist or plist at the boundary |
| style, Functions | keywords beyond three or four parameters | positions in a constructor: with keywords a missing one is nil |
| jsonrpc | false apart from nil, since its protocol tells it from an absent key | the same as nil, unless the difference matters |
| elisp, Handling Errors | `with-demoted-errors` around code that should be robust | only for work that nobody misses |
| np-2017-01-30 | `push` and `nreverse` for a list a function builds | allowed there; the rule is about a list that others hold |
| np-2012-08-15 | replace a primitive with `flet` in a test | your adapter's own functions only, since native compilation |
| elisp, Input to Processes | the end-of-file a terminal gets is harmless | `:connection-type 'pipe`: the terminal drops a long line |
| elisp, Filter Functions | an error in a filter is caught | catch it at the edge: it ends a batch run |

## README.md

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Put the four rules before everything else | owner's decision; the style of the neighboring code comes second | |
| Read [processes] before code that starts a | probe | |
| Without the elisp package, check with `eask lint` | probe | |

### 1. Model the domain in types and functions

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Hold domain data in a `cl-defstruct` with | np-2018-02-14 | A plist or alist helps with this problem, but those are better suited for informal, externally-supplied data, not for internal structures with fixed slots. |
| Keep what a feature decides together, its | agent-shell-contributing | move helper functions to a dedicated file |
| Mark a private name with `--`, and | elisp, Coding Conventions; style, Naming | Use two hyphens to separate prefix and name if the symbol is not meant to be used by other packages. |
| Write no EIEIO class. Use `cl-defmethod` on | np-2018-02-14; elisp, Generic Functions | there’s not really much left for EIEIO — besides bad ideas like multiple inheritance and method combination |

### 2. Make illegal states unrepresentable

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Give each state that has data of | king-parse; cl, Structures | Use a data structure that makes illegal states unrepresentable. |
| Write every struct as below: `(:constructor nil)` | cl, Structures; np-2014-03-19 | Specifying ‘nil’ as an argument means that no standard constructor should be generated at all. |
| Return a refusal as a value. A | owner's decision; a struct with one text in it says no more than a tagged list | |
| Branch over your own variants with `pcase-exhaustive` | elisp, pcase Macro; pcase-el, `pcase-exhaustive` | Otherwise, ‘pcase’ evaluates to ‘nil’. |
| Name two modes with symbols, `act` and | king-parse | Avoid the temptation to just stick a `Bool` in a record somewhere because it’s needed by the function you’re currently writing. |
| Store no fact twice: compute a total | king-parse | Duplicating the same data in multiple places introduces a trivially representable illegal state: the places getting out of sync. |
| Declare a decision `(declare (side-effect-free t))`: the | news-30; elisp, Declare Form | The warning will only be issued for calls to functions declared 'important-return-value' or 'side-effect-free' (but not 'error-free'). |

### 3. Parse, don't validate

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Parse a plist, JSON object, buffer text | king-parse | Ideally, this should happen at the boundary of your system, before *any* of the data is acted upon. |
| Anchor a pattern that checks input with | elisp, Regexp Backslash; relint | matches the empty string, but only at the beginning of the buffer or string being matched against |
| Check the text before `string-to-number`, which never | elisp, String Conversion | (string-to-number "X256") ⇒ 0 |
| Turn an outside word into a symbol | probe | |
| Pass `:null-object nil :false-object nil` to `json-parse-string` | elisp, Parsing JSON | By default, the remaining two are represented, respectively, by the symbols ‘:null’ and ‘:false’. |
| `json-serialize` takes a vector for an array | news-30, JSON; elisp, Parsing JSON | 'json-serialize' now always returns a unibyte string. |
| Check a date by formatting it back | elisp, Time Calculations | a ‘nil’ argument represents the current time with infinite resolution |
| Tell an absent key from a stored | elisp, Plist Access | Comparisons are done with PREDICATE, which defaults to ‘eq’. |
| Read a foreign plist with `plist-get`: a | elisp, Destructuring with pcase Patterns | either an error is signaled or the body is run with some of the variables bound to arbitrary values like ‘nil’ |
| Store a plist, and read it with | np-2018-02-14; elisp, Output Variables | once a structure has been serialized, there’s no more changing the `cl-defstruct` definition |

### 4. Functional core, imperative shell

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Hand a decision everything it reads: the | bernhardt-f; ert, Useful Techniques | testing the functional pieces is very easy, and it often naturally allows isolated testing with no test doubles |
| Pass it no function that loads or | bernhardt-f | It also leads to an imperative shell with few conditionals |
| A command parses its input, calls the | protesilaos, Interactive | they will continue to work just fine if called directly from Lisp |
| Where one command writes more than one | owner's decision; the shape of Terraform's plan and apply | |
| Let the write notice what changed meanwhile | elisp, Writing to Files | but instead it signals an error ‘file-already-exists’ if the file already exists |
| Keep state in one owner, a `defvar-local` | ert, Tests and Their Environment | each test should leave its environment in the same state it found it in |
| Move existing code one decision at a | owner's decision | |

### Errors

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Return a value for an outcome the | king-parse | Treat functions that return `m ()` with deep suspicion. |
| Give the package one root condition, and | elisp, Error Symbols | make it possible to categorize errors at various levels of generality |
| Name the condition you expect. A handler | elisp, Error Symbols | up to the condition name ‘error’ which takes in all kinds of errors (but not ‘quit’) |
| Translate a low-level condition only where a | probe | |
| Use `ignore-errors` and `with-demoted-errors` only for work | probe; the manual asks for `with-demoted-errors` where code should be robust | |
| Release in `unwind-protect`, and let no cleanup | elisp, Cleanups | is _not_ guaranteed to evaluate the rest of them |
| Print foreign text through a format, `(message` | elisp, Signaling Errors | Instead, use ‘(error "%s" STRING)’. |
| Draw tokens from `(secure-hash 'sha256 'iv-auto 32)` | elisp, Random Numbers | If you need a random nonce for cryptographic purposes, using ‘random’ is typically not the best approach |
| Keep a secret out of structs and | probe | |

### Lists

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| `sort` with a predicate, `delete`, `delete-dups`, `nreverse` | elisp, Sequence Functions; news-30 | When using this form, sorting is always done in-place. |
| Build with `list` what holds a value | elisp, Rearrangement | A common pitfall is to use a constant list as a non-last argument to ‘nconc’. |
| Loop over a list, and walk a | elisp, Compilation Tips | Use iteration rather than recursion whenever possible. |
| Pass a function as `#'name`, and hook | style, Lambdas; melpa, Making your package ready for inclusion; elisp, Setting Hooks; 1 more | for local bindings and function calls, *not* for hooks or global variables |

### Buffers and files

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Take the buffer as an argument, and | elisp, Current Buffer; elisp, Narrowing | make sure that the same buffer is current at the beginning and at the end of the local binding's scope |
| Read the match data directly after the | elisp, Simple Match Data; protesilaos | you should query the match data immediately after searching, before calling any other function that might perform another search |
| Take text out with `buffer-substring-no-properties` and `match-string-no-properties`. | elisp, Buffer Contents | except that it does not copy text properties, just the characters themselves |
| Keep a place that must follow edits | elisp, Atomic Changes | it unmakes all the changes in that buffer that were during the execution of the body |
| Make a file name from an outside | elisp, File Name Components | This function returns the nondirectory part of FILENAME. |
| Run a short program with `call-process` and | elisp, Synchronous Processes | 0 means success, and any other value means failure |
| Replace a file in one step | elisp, Changing Files | Replace the old file without confirmation if OK-IF-ALREADY-EXISTS is any other value. |
| Read it with `coding-system-for-read` bound to `utf-8` | probe: one byte that is no UTF-8 makes `insert-file-contents` choose Latin-1 for the whole file | |

### Loading, modes and keys

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Loading a file changes nothing: no hook | elisp, Coding Conventions; style, Loading and Autoloading; np-2013-05-23 | Simply loading a package should not change Emacs's editing behavior. |
| Let a mode undo all it started | elisp, Major Mode Conventions | This runs the normal hook ‘change-major-mode-hook’, then gets rid of the buffer-local variables of the major mode previously in effect. |
| Derive a list from `special-mode` and bind | elisp, Key Binding Conventions | Sequences consisting of ‘C-c’ followed by any other ASCII punctuation or symbol character are allocated for minor modes. |
| Advise no function of another package while | elisp, Coding Conventions | It is likewise a bad idea for one Lisp package to advise a function in another Lisp package |
| In a macro, bind with `cl-with-gensyms`, evaluate | elisp, Argument Evaluation; cl, Macro-Writing Macros; style, Macros | evaluates the argument expressions exactly once unless repeated evaluation is part of the intended purpose |

### Lints

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Fix the cause. Otherwise silence one warning | elisp, Compiler Errors | We recommend that you use ‘with-suppressed-warnings’ instead |

### Tests

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Test each branch of a decision, and | ert, Useful Techniques | several times with various combinations of arguments and compares the return value to the expected return value |
| Give `should-error` its `:type` and compare the | ert, The should Macro | The ‘:type’ argument to ‘should-error’ is optional; if absent, any type of error is accepted. |
| Take files and buffers from `ert-x`: `ert-with-temp-directory` | ert, Helper Functions | It deletes the temporary file after BODY exits normally or non-locally. |
| Test the function behind a command, not | elisp, Batch Mode | input that would normally come from the minibuffer is read from the standard input descriptor |
| Test a mode on and off, and | news-28 | no longer run the hooks 'kill-buffer-hook' |
| Pass a value instead of replacing a | ert, Mocks and Stubs | ERT does not have built-in support for mocks or stubs. |
| Touch no file of the user. `emacs` | ert, Tests and Their Environment | each test should leave its environment in the same state it found it in |
| Keep a file of every released format | owner's decision; the same rule in every language here | |
| Run git without the caller's repository and | probe | |
| An entry without `=` unsets the variable. | elisp, System Environment | removes VARIABLE from the environment |

## modernization.md

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| `Package-Requires` names the floor. package-lint reports a | compat, Introduction | Compat provides replacement functions with extended functionality for functions that are already defined |
| 30.1 \| `sort` with `:key`, `:lessp`, or | news-30 | arguments after the first are keyword/value pairs, all optional |
| 31.1 \| `take-while`, `hash-table-contains-p`, `oddp`, `checkdoc-batch` \| | news-31 | Nested backquotes are no longer supported in Pcase patterns. |
| From 30.1 on log a failure with | elisp, Handling Errors | HANDLER is called in the dynamic context where the error happened |
| One backquote matches at any depth, `` | probe | |

## processes.md

| Rule | Sources | Quote from the first |
| --- | --- | --- |

### Processes

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Start a long program with `make-process`. Collect | elisp, Asynchronous Processes | it is often better to use a pipe, because pipes are more efficient |
| Call `process-send-eof` right after the start of | elisp, Input to Processes |  |
| A chunk is not a line: keep | elisp, Filter Functions; jsonrpc, `jsonrpc--process-filter` | The output to the filter may come in chunks of any size. |
| In a sentinel read `process-status` and `process-exit-status` | elisp, Sentinels | this is not an exhaustive list of event strings |
| Where `default-directory` may be remote, call `process-file` | elisp, Asynchronous Processes | If you want to run a process in a remote directory, pass ‘:file-handler t’ to ‘make-process’. |
| It drops a last line without a | jsonrpc, `jsonrpc--process-filter`; elisp, Input to Processes; elisp, Asynchronous Processes | Problematic recursive process filters may happen |
| Its stderr joins the output unless you | elisp, Accepting Output | (while (accept-process-output stderr-process)) |
| A callback that sends or waits runs | probe: a filter that sends reads its next chunk before it returns, and the lines arrive out of order | |

### Callbacks and timers

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Let no timer, filter or sentinel wait | elisp, Timers; elisp, Filter Functions | Emacs binds ‘inhibit-quit’ to ‘t’ before calling the timer function |
| Capture `default-directory` and options in lexical variables | probe | |
| Test `(buffer-live-p buffer)` first, and drop the | elisp, Filter Functions | They should also check whether the buffer is still alive |
| Catch at the edge of a callback | timer, `timer-event-handler` | Error running timer |
| Keep a mode's timer or process in | probe | |
| Check again after `accept-process-output`, `sit-for` or a | elisp, Input to Processes | It also allows filters (including the one currently running), sentinels and timers to run |
| Bind `inhibit-quit` only around a step that | elisp, Quitting | when you wish to make sure that quitting does not happen within a critical section of the program |

### A core that waits

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Keep attempts and pauses in the core | probe | |

### Tests

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Test framing and pauses as functions on | ert, Useful Techniques | writing tests is much easier if the code under test was structured with testing in mind |
| Give every wait for a process a | elisp, Accepting Output; elisp, Timers | it has a race condition and can miss some output if ‘process-live-p’ returns ‘nil’ while the connection still contains data |

## Names of the sources

| Name | Where |
| --- | --- |
| agent-shell-contributing | [`AGENTS.md`](https://github.com/xenodium/agent-shell/blob/main/AGENTS.md), `CONTRIBUTING.org`, `74c58741eda2`, 2026-02-20; `37f826155834`, 2026-11-18 |
| bernhardt-f | [Functional Core, Imperative Shell](https://www.destroyallsoftware.com/screencasts/catalog/functional-core-imperative-shell), [Boundaries](https://www.destroyallsoftware.com/talks/boundaries), pages as opened |
| cl | [CL-Lib](https://www.gnu.org/software/emacs/manual/html_node/cl/), Info file, 31.1.50 |
| compat | [`compat.texi`](https://github.com/emacs-compat/compat/blob/main/compat.texi), `90880f814195`, 2026-09-13 |
| elisp | [Emacs Lisp Reference Manual](https://www.gnu.org/software/emacs/manual/html_node/elisp/), Info file of the installed Emacs, 31.1.50 |
| ert | [ERT](https://www.gnu.org/software/emacs/manual/html_node/ert/), Info file, 31.1.50 |
| jsonrpc | `jsonrpc.el`, installed, 1.0.29 |
| king-parse | [Parse, don't validate](https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/), [Names are not type safety](https://lexi-lambda.github.io/blog/2020/11/01/names-are-not-type-safety/), 2019-11-05, 2020-11-01 |
| melpa | [`CONTRIBUTING.org`](https://github.com/melpa/melpa/blob/master/CONTRIBUTING.org), `e308f8109772`, 2026-11-01 |
| pcase-el, timer | `pcase.el`, `timer.el`, installed, 31.1.50 |
| protesilaos | [Emacs Lisp Elements](https://protesilaos.com/emacs/emacs-lisp-elements), 2.0.0, 2025-12-10 |
| style | [The Emacs Lisp Style Guide](https://github.com/bbatsov/emacs-lisp-style-guide/blob/master/README.org), `6de6c4bd6ab3`, 2026-03-31 |
