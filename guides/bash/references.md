# Sources of the Bash Rules

Look here when a rule is in doubt or about to change; writing Bash does not need this page. Every line of the pages has a row, named by its opening words. A line without a published source says what it rests on. A probe ran in Bash 3.2.57 and 5.3.20 on macOS 26.5, most also in 5.2.37 on Debian 13, with ShellCheck 0.11.0 under the package's settings.

- `manual` with a name is a section of the Bash Reference Manual, `faq`, `pitfalls` and `bashguide` a number or page of Greg's wiki.
- Short names are resolved in [the last section](#names-of-the-sources), each with the revision that was read.

## Where the sources differ

| Source | Says | The pages |
| --- | --- | --- |
| google, When to use Shell | another language beyond 100 lines | another language once the data needs types |
| gitlab, Avoid using shell scripts | another language from the start | a script for the wiring |
| faq 105, ysap | no `set -e` | `set -e`, with its gaps named |
| google, Pipes to While; faq 20 | `done < <(find …)` | a file, since that form hides that `find` failed |
| maxwell, Issues & Solutions | `\|\| true` | the one status you expect |
| faq 62 | the trap before the creation, with a test | the trap right after it |
| google, main | a call to `main` as the last line | a guard around it, so that a test can source the file |
| faq 28 | sources the settings | reads them as `key=value` lines or JSON |
| ysap | braces only where they are needed | always: the package's lint asks for them |
| brew, Code | the reason for an exception on a line of its own | behind the code, so that the two stay together |
| asdf, `bin/list-all` | `sort -V` is not portable | macOS 26 has it; older systems and busybox may not |

## README.md

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Put the four rules before everything else | owner's decision; git and Google put the existing style first | |
| Read [versions and platforms] before a script | google, ShellCheck; nixpkgs, writeShellApplication | It is recommended for all scripts, large or small. |

### 1. Model the domain in functions and named values

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Name a value with its unit, `keep_days`. | king, Parsing, not validating, in practice | write functions on the data representation you wish you had, not the data representation you are given |
| Move the decision to a language with | google, When to use Shell; faq 6; process-management | If you're mostly calling other utilities and are doing relatively little data manipulation, shell is an acceptable choice for the task. |

### 2. Make illegal states unrepresentable

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Hold a state in one variable with | king, Parsing, not validating, in practice; shellcheck-wiki SC2249; manual, Conditional Constructs | Use a data structure that makes illegal states unrepresentable. |
| Set every variable before the first read | faq 35; manual, Environment; google, Use Local Variables; 2 more | This ensures we are not contaminated by variables from the environment. |

### 3. Parse, don't validate

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Parse each argument, environment variable and line | king, The power of parsing; manual, Shell Arithmetic; faq 54; 2 more | a parser is just a function that consumes less-structured input and produces more-structured output |
| Put no unparsed text into `-eq`, `-lt` | chazelas 172109; manual, Bash Conditional Expressions; pitfalls 7; 1 more | one shouldn't use uninitialised or non-sanitized external data in arithmetic expressions in shells. |
| Ask a map for a key by | pitfalls 61; pitfalls 62 | Even worse, it introduces a CodeInjection if the $key contains CommandSubstitution syntax. |
| Read settings as `key=value` lines or JSON | faq 28 | it's a good idea to keep configuration and code separate |
| Hand data to another program as data | pitfalls 52; pitfalls 29; faq 21; 2 more | The correct approach is to separate the filename argument from the script argument |
| Refuse a file name from outside that | probe: `..`, a slash and a newline are refused, `Anna & Tom` and `O'Neill` pass; a pattern for names refuses what people write | |
| Read one value of JSON with `jq` | jq, Invoking jq; jq, Invoking jq; curl, `--fail` | 1 if the last output value was either false or null, or 4 if no valid result was ever produced |
| Read a list with `jq -r`, refuse | manual, Word Splitting; probe |  |
| Fetch with `curl -fsS`: without `-f` an | curl, `--fail`; jq, Invoking jq; curl, `--fail` | By default, curl does not consider HTTP response codes to indicate failure. |

### 4. Functional core, imperative shell

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Let a decision that counts, compares or | bernhardt; shellcheck-wiki SC2310 | because values don't change, you can call functions and know that only their return value matters |
| Which step follows which state is such | bernhardt; king, The danger of validation | This functional core is surrounded by a shell of imperative code |
| Give `main` the reads, the clock and | bernhardt; king, The danger of validation | This functional core is surrounded by a shell of imperative code |
| Write one step of a plan a | probe: `read -r verb name` takes the blank off the file `a `, and the plan deletes `a` | |
| Check each tool the system may lack | shellcheck-wiki SC2230 | `command -v` is a POSIX standard builtin, which uses the same lookup mechanism that the shell itself would. |
| The last four lines let a test | faq 28 | $BASH_SOURCE expands empty when bash does not know where the executing code comes from. |

### Where strict mode does not look

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Write one command a line. `a &&` | manual, The Set Builtin; maxwell, Short-Circuiting Considerations | part of any command executed in a ‘&&’ or ‘\|\|’ list except the command following the final ‘&&’ or ‘\|\|’ |
| `set -e` is off in a function | manual, The Set Builtin; nvm, Test Writing Guidelines; shellcheck-wiki SC2310 | none of the commands executed within the compound command or function body will be affected by the ‘-e’ setting |
| `set -e` is off inside `$(…)`: put | manual, Command Execution Environment; shellcheck-wiki SC2311 | When not in POSIX mode, Bash clears the ‘-e’ option in such subshells |
| Assign a substitution on a line of | google, Use Local Variables; shellcheck-wiki SC2155; git-tests, Do's & don'ts | the `local` builtin does not propagate the exit code from the command substitution |
| Do not loop at the end of | pitfalls 8; bats-contributing, Process substitution; faq 105 | won't propagate outside the while loop because each command in a pipeline is executed in a separate SubShell |
| Under `pipefail` a reader that stops early | pitfalls 60; faq 105 | the above will sometimes claim "foo not found" even when foo was found. |
| Match the one status you expect: `grep` | gnu-grep, Exit Status; pitfalls 60 | Normally the exit status is 0 if a line is selected, 1 if no lines were selected, and 2 if an error occurred. |
| Keep the status of a command with | shellcheck-wiki SC2181; google, Arithmetic; manual, Bourne Shell Builtins | Notice that `!` will overwrite `$?` value. |
| Collect `pids+=("$!")` and call `wait "${pid}" \|\|` | posix wait | it shall wait until all process IDs known to the invoking shell have terminated and exit with a zero exit status |

### Files and streams

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Loop over the files of one folder | google, Wildcard Expansion of Filenames; pitfalls 3; manual, Filename Expansion; 1 more | it's a lot safer to expand wildcards with `./*` instead of `*` |
| Read the files of a tree from | bats-contributing, Process substitution; git-tests, Do's & don'ts; posix find; 3 more | It is impossible to directly determine the exit status of a process substitution |
| For lines, add `\|\| [[ -n ${line}` | shellcheck-wiki SC2095; faq 89; faq 1 | Commands that process stdin will compete with the `read` statement for input. |
| Replace a file by a whole one | faq 21; pitfalls 13 | The preferred way to modify a file is to create a new file within the same file system, write the modified content into it |
| Give it finished text, `text=$(render)` and then | probe: `render | replace conf` leaves half an output in place when `render` fails | |
| Trap `EXIT` alone; it also runs on | signal-trap; pashley; cracauer | So to clean up, just trap EXIT and call a cleanup function from there. Don't trap a bunch of signals. |
| Create what may exist only once with | faq 45; debian 10.4 | a time window between checking and creating the file, during which other programs may act |
| Delete with `rm -rf -- "${dir:?}"`, and | shellcheck-wiki SC2115 | Using `:?` will cause the command to fail if the variable is null or unset. |
| Keep a list in an array and | bash-guide, Practices; google, Arrays; faq 50 | You should use arrays for nearly all of these cases. |
| Print with `printf '%s\n'`: `echo` swallows `-n`. | google, STDOUT vs STDERR; posix echo; pitfalls 14 | All error messages should go to `STDERR`. |
| Retry a command with a list of | shellcheck-wiki SC2015 | In this case, if `A` is true but `B` is false, `C` will run. |
| Make a file for a secret under | curl, `--user`; macos mktemp | This is not enough to protect credentials from possibly getting seen by other users on the same system |

### What a script inherits

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Find its own files by `self=$(realpath --` | pitfalls 48 | A script can make itself immune to a CDPATH inherited from the environment by always prepending ./ to relative paths |
| Clear Git's variables before working on another | git-rev-parse, `--local-env-vars`; githooks, Description | List the GIT_* environment variables that are local to the repository |
| A file meant for `source` sets no | nvm, Compatibility; shellcheck-wiki SC2148; manual, Bourne Shell Builtins | Leave the caller's shell as it was: options, traps, working directory, and variables (use `local`) |
| Quote a variable inside a replacement, `${text/x/"${new}"}` | google, Variable expansion; manual, Shell Parameter Expansion; news 5.2, x; 1 more | Prefer brace-delimiting all other variables. |

### Lints

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Put an exception directly above its command | shellcheck-wiki Directive | The comment can also be added at the end of the directive line. |

### Tests

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Source the script and call its decisions | mise, E2E on Cloud Agents; nvm, Test Writing Guidelines; bernhardt | Isolated e2e uses `env -i` and a fake `HOME` |
| Run the rest as `env -i HOME="${box}"` | mise, E2E on Cloud Agents; nvm, Test Writing Guidelines; bernhardt | Isolated e2e uses `env -i` and a fake `HOME` |
| Test with a name that holds a | owner's decision; the names and ends the trials went wrong on | |

## platforms.md

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| macOS ships Bash 3.2 in `/bin` and | bash-guide, Practices; manual, Shell Scripts; probe, `launchctl print` of a service | For example in macOS, the default Bash version is permanently 3.2 due to GPL 2.0. |

### The floor

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Write for Bash 4.4 and say so | bash-guide, Practices; probe `r/v.sh` | make note of which version of Bash is required to run your script |
| 4.0 \| `declare -A`, `mapfile`, `globstar`, `${v^^}` | news 4.0 | The shell provides associative array variables, with the appropriate support to create, delete, assign values to, and expand them. |
| 4.2 \| `[[ -v x ]]`, `printf` | news 4.2, f and m | The printf builtin has a new %(fmt)T specifier, which allows time values to use strftime-like formatting. |
| 4.3 \| `local -n`, `wait -n` | news 4.3, w and cc | The `wait' builtin has a new `-n' option to wait for the next child to change status. |
| 4.4 \| `inherit_errexit`, `mapfile -d ''`, `${v@Q}` | compat 53 | Bash-4.4 no longer considers a reference to ${a[@]} or ${a[*]}, where `a' is an array without any elements set |
| `EPOCHSECONDS`, `wait -p` and `${ cmd; }` | news 5.0; news 5.1; news 5.3 | There is an EPOCHSECONDS variable, which expands to the time in seconds since the Unix epoch. |
| expand an array that may be empty | faq 112 | An empty array becomes an error (in bash 4.3, but not in bash 4.4 |
| fill an array in a loop with | pitfalls 30 | tr '[:upper:]' '[:lower:]' |
| end an assertion with `\|\| die`: a | compat 45; bats-docs, gotchas | Bash-4.1 implements the current Posix specification for `set -e' and exits when any command fails, not just a simple command or pipeline. |
| put a loop into a function and | probe on 3.2.57, 5.2.37 and 5.3 | `while …; done <./missing` goes on with status 0 in 3.2 and ends the script in the others; `each <./missing` ends it in all |
| expect that `declare -A` fails and that | probe `r/m32.sh` | `declare -A` is an invalid option; after `m[b]=2; m[a]=1` both keys read 1, and the length is 1 |
| quote for a remote shell with `"$(printf` | shellcheck-wiki SC2029 | you may need to add a layer of escaping with e.g. `printf %q` |
| assign a replacement first, `x=${text/a/"${new}"}`: inside double | faq 21 | make sure you do not put quotes around the assignment's right hand side. |

### The tools

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| `sed -i 's/…/'` \| `sed -i.bak`, or | gnu-sed, Command-Line Options; macos sed | If no extension is supplied, the original file is overwritten without making a backup. |
| `\+`, `\\|`, `\s`, `\b` in `sed` \| | posix sed, `-E`; gnu-sed, regexp extensions; probe `t/` | Match using extended regular expressions. |
| `\d`, `\s` in `[[ =~ ]]` \| | manual, Conditional Constructs | considered a POSIX extended regular expression |
| `date -d yesterday` \| hand the date | macos date; coreutils, date | Adjust (i.e., take the current date and display the result of the adjustment; not actually set the date) |
| `stat -c %s` \| `wc -c <"${file}"` | posix wc | Write to the standard output the number of bytes in each input file. |
| `grep -P`, `grep -lZ` \| `grep -E` | macos grep; gnu-grep, grep Programs | Prints a zero-byte after the file name. |
| `xargs -d '\n'` \| `xargs -0` | macos xargs | Change xargs to expect NUL (``\0'') characters as separators, instead of spaces and newlines. |
| `find -printf`, `find` without a path \| | posix find; macos find | If any invocation returns a non-zero value as exit status, the find utility shall return a non-zero exit status. |
| `head -n -1`, `tac`, `nproc` \| `sed` | coreutils, head; macos head | if num is prefixed with a ‘-’, print all but the last num lines of each file |
| `timeout` \| `curl --max-time`; `perl -e 'alarm` | curl, `--max-time`; faq 68 | Set the maximum time in seconds that you allow each transfer to take. |
| `flock` \| [Perl] | macos lockf; flock | A timeout of 0 may be given, in which case lockf will fail unless it can acquire the lock immediately. |
| `mktemp --suffix`, `X`s before a suffix \| | macos mktemp; coreutils, mktemp | The template may be any file name with some number of ‘Xs’ appended to it |
| `cp --reflink`, `install -D`, `ln -T`, `du` | coreutils, cp; macos install; macos ln | Perform a lightweight, copy-on-write (COW) copy, if supported by the file system. |
| `getopt` for long options \| `while (($#))` | faq 35 | If you want to handle GNU-style --long-options or Tcl-style -longopts, a manual loop is your only choice. |
| `wc` prints blanks before the number on | posix wc; probe `r/x.sh` | Write to the standard output the number of bytes in each input file. |
| Order and ranges depend on the locale | coreutils, sort; compat 13; nvm, Shell-Specific Considerations | Unless otherwise specified, all comparisons use the character collating sequence specified by the LC_COLLATE locale. |
| `readlink -f`, `realpath`, `sha256sum`, `base64 -d`, `sort` | macos readlink; macos xargs | If the -f option is specified, the output is canonicalized by following every symlink |

### A lock

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| This one ends with the script and | probe: of 40 runs at once one held it, and it was free after `kill -9` | |
| Start what outlives the script with `9>&-` | flock, `--close` |  |

## Names of the sources

| Name | Where |
| --- | --- |
| asdf | [Create a plugin](https://github.com/asdf-vm/asdf/blob/master/docs/plugins/create.md), `a391bbe6e` |
| bash-guide | [BashGuide](https://mywiki.wooledge.org/BashGuide): Practices, Sourcing; the other chapters, raw pages of the day |
| bats-contributing, bats-docs | [bats-core](https://github.com/bats-core/bats-core): `docs/CONTRIBUTING.md`; `docs/source/gotchas.rst`, `writing-tests.md`, `76427d9`, 2026-12-23 |
| bernhardt | [Functional Core, Imperative Shell](https://www.destroyallsoftware.com/screencasts/catalog/functional-core-imperative-shell), Gary Bernhardt, 2012 |
| brew | [`AGENTS.md`](https://github.com/Homebrew/brew/blob/main/AGENTS.md), `7b69e9a0f` |
| chazelas | [Security implications of unsanitized data in arithmetic](https://unix.stackexchange.com/a/172109), [of unquoted variables](https://unix.stackexchange.com/a/171347), Stéphane Chazelas, of the day |
| coreutils, gnu-sed, gnu-grep | [GNU manuals](https://www.gnu.org/manual/), coreutils 9.13, sed 4.10, grep 3.12, findutils and gawk of the day |
| debian | [Debian Policy 10.4, Scripts](https://www.debian.org/doc/debian-policy/ch-files.html#scripts), of the day |
| faq | [BashFAQ](https://mywiki.wooledge.org/BashFAQ) 1, 2, 4, 5, 6, 20, 21, 22, 24, 28, 31, 35, 36, 45, 48, 50, 53, 54, 61, 62, 68, 71, 73, 82, 87, 89, 100, 105, 112, 119, raw pages of the day |
| flock | [`flock.1.adoc`](https://github.com/util-linux/util-linux/blob/master/sys-utils/flock.1.adoc), util-linux, master |
| git-rev-parse, githooks | [git-rev-parse](https://git-scm.com/docs/git-rev-parse), [githooks](https://git-scm.com/docs/githooks), of the day |
| git-tests | [`Documentation/CodingGuidelines`](https://github.com/git/git/blob/master/Documentation/CodingGuidelines), [`t/README`](https://github.com/git/git/blob/master/t/README), `b8df996a2` |
| gitlab | [Shell scripting standards](https://docs.gitlab.com/development/shell_scripting_guide/), `d7b9a6176` |
| google | [Shell Style Guide](https://google.github.io/styleguide/shellguide.html), `c0dac57`, 2026-12-16 |
| jq, curl | [jq manual](https://jqlang.org/manual/), [curl man page](https://curl.se/docs/manpage.html), of the day |
| king | [Parse, don't validate](https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/), Alexis King, 2019 |
| macos | `man` pages of macOS 26.5.1 (25F80): `sed`, `grep`, `find`, `mktemp`, `lockf`, `stat`, `date`, `xargs`, `head`, `wc`, `awk`, `cp`, `install`, `ln`, `du`, `readlink`, `realpath`, `base64`, `sort`, `re_format`, `getopt`, `launchd.plist`, `crontab`, `ssh`, 25F80 |
| manual | [Bash Reference Manual](https://www.gnu.org/software/bash/manual/bash.html), `doc/` of the tarball, 5.3, 2025-05-30 |
| maxwell | [Unofficial Bash Strict Mode](http://redsymbol.net/articles/unofficial-bash-strict-mode/), Aaron Maxwell, of the day |
| mise | [`AGENTS.md`](https://github.com/jdx/mise/blob/main/AGENTS.md), `3841b1b15` |
| news, compat | `NEWS`, `COMPAT` in [bash-5.3.tar.gz](https://ftp.gnu.org/gnu/bash/), 5.3, sha256 `0d5cd869…` |
| nixpkgs | [Trivial build helpers](https://github.com/NixOS/nixpkgs/blob/master/doc/build-helpers/trivial-build-helpers.chapter.md), `writeShellApplication`, `a513de42b` |
| nvm | [`AGENTS.md`](https://github.com/nvm-sh/nvm/blob/master/AGENTS.md), `01af48609` |
| pashley | [Writing Robust Bash Shell Scripts](https://www.davidpashley.com/articles/writing-robust-shell-scripts/), 2013 |
| pitfalls | [BashPitfalls](https://mywiki.wooledge.org/BashPitfalls), Greg's wiki, raw page of the day |
| posix | [POSIX.1-2024](https://pubs.opengroup.org/onlinepubs/9799919799/), Shell Command Language 2.6.3, 2.12, `set` and `trap` in 2.15, and the utilities the pages name, Issue 8 |
| shellcheck-wiki | [ShellCheck wiki](https://github.com/koalaman/shellcheck/wiki), `eb00818`, 2026-12-25 |
| signal-trap | [SignalTrap](https://mywiki.wooledge.org/SignalTrap), [ProcessManagement](https://mywiki.wooledge.org/ProcessManagement), raw pages of the day |
| ysap | [Bash Style Guide](https://github.com/bahamas10/bash-style-guide), Dave Eddy, `e11851dfb` |
