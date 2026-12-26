---
paths: "**/*.sh, **/*.bash"
---

# Bash Guide

Put the four rules before everything else here, before the style of existing code and convenience. They hold for the code the task touches. Where one does not seem to fit, decide yourself, stay as close to it as the case allows, and say so in your report.

Read [versions and platforms](platforms.md) before a script that has to run in Bash 3.2, on macOS and Linux both, or with `sed`, `date`, `stat`, `find` or `mktemp` options. Check with `hk check --all`; without the bash package with `shellcheck`, `shfmt --diff` and the script's tests.

## 1. Model the domain in functions and named values

- Name a value with its unit, `keep_days`.
- Move the decision to a language with types once it needs nested data, a fraction, or more JSON than one `jq` filter. The script keeps the wiring.

## 2. Make illegal states unrepresentable

- Hold a state in one variable with named values, `mode=plan`, not in two flags. Read it in a `case` that names every value and ends in `*) die "unknown mode: ${mode}" ;;`: `[[ ${mode} == plan ]]` lets a new value pass unseen.
- Set every variable before the first read: a `verbose=1` in the caller's environment reaches `${verbose:-}`. Write your own names in lower case, and `local` for each one in a function: a called function changes its caller's variable of that name. Print a result, and leave none in a global: only what a trap needs is one.

## 3. Parse, don't validate

- Parse each argument, environment variable and line once, where it comes in: `[[ $1 =~ ^[0-9]{1,9}$ ]] || die …`, then `keep=$((10#$1))`, since `08` is an error and `010` is 8. Make it a function where two places need it. `grep -qE '^[0-9]+$'` accepts a text whose first line fits.
- Put no unparsed text into `-eq`, `-lt`, `(( ))`, `$(( ))`, the index of a plain array, `${text:$1:1}` or `local -i`: they evaluate it, and `HOME[$(cmd)0]` runs `cmd`. No lint reports it.
- Ask a map for a key by `${seen[${key}]+x}`, count by `seen[${key}]=$((${seen[${key}]:-0} + 1))` and delete in single quotes, `unset 'seen[${key}]'`.
- Read settings as `key=value` lines or JSON through a parser; `source` only the script's own library.
- Hand data to another program as data: `bash -c '… "$1"' _ "${x}"`, `jq --arg x "${x}"`, `ENVIRON["x"]` in awk, `grep -F -e "${x}"`, not inside the program's text or a `sed` replacement. `ssh` joins its arguments and the remote shell splits them again: `ssh "${host}" rm -- "${file@Q}"`.
- Refuse a file name from outside that leaves its folder or breaks a line, `case ${name} in '' | . | .. | */* | *$'\n'*) die "not a file name: ${name}" ;; esac`. A blank or an `&` is no reason to refuse one, and `--` or `./` disarms a leading dash.
- Read one value of JSON with `jq -er '.field'`: without `-e` a missing field prints `null` and succeeds. For a boolean add `| values | tostring`, since `false` fails too.
- Read a list with `jq -r`, refuse in the filter what must be there, and separate fields by `\u001f`, since a tab joins empty ones: `.[] | [.id // error("no id"), .owner // ""] | join("\u001f")`, read by `IFS=$'\x1f'`.
- Fetch with `curl -fsS`: without `-f` an error page counts as data.

## 4. Functional core, imperative shell

- Let a decision that counts, compares or has several conditions take arguments or standard input and print its verdict, without files, clock or globals. Read it with `verdict=$(fate "${age_days}")` and a `case`: a function that answers by its status is refused in an `if` (SC2310). An effect that can fail stands there itself, `if mkdir -- "${lock}"`.
- Which step follows which state is such a decision too. What runs `tar` or `rm` is told the step and asks for no state:

```bash
# Prints the next step for a host in state $1, last seen $2 days ago.
next_step() {
  case $1 in
    new) printf 'enroll\n' ;;
    enrolled) if (($2 > 30)); then printf 'retire\n'; else printf 'keep\n'; fi ;;
    retired) printf 'keep\n' ;;
    *) die "unknown state: $1" ;;
  esac
}
```

- Give `main` the reads, the clock and the writes, and finish what can refuse before the first write. Where a dry run is asked for, print the plan as lines and let the other mode carry out the same lines.
- Write one step of a plan a line, the name last, and read it by `IFS= read -r line`, `verb=${line%% *}` and `name=${line#* }`: `read -r verb name` cuts the blanks at a name's ends.
- Check each tool the system may lack with `command -v` before the first effect.

```bash
#!/usr/bin/env bash
set -euo pipefail

die() {
  printf '%s: %s\n' "${0##*/}" "$*" >&2
  exit 1
}

# Reads backups, newest first; prints those beyond the first $1.
outdated() {
  local -r keep=$1
  local backup seen=0
  while IFS= read -r backup; do
    seen=$((seen + 1))
    if ((seen > keep)); then printf '%s\n' "${backup}"; fi
  done
}

main() {
  (($# == 2)) || die "usage: ${0##*/} <directory> <keep>"
  local -r directory=$1
  local keep path backup newest='' delete
  [[ -d ${directory} ]] || die "not a directory: ${directory}"
  [[ $2 =~ ^[0-9]{1,4}$ ]] || die "not a count from 0 to 9999: $2"
  keep=$((10#$2))
  for path in "${directory}"/db-*.sql.gz; do
    if [[ ! -f ${path} ]]; then continue; fi
    backup=${path##*/}
    [[ ${backup} =~ ^db-[0-9]{4}-[0-9]{2}-[0-9]{2}\.sql\.gz$ ]] \
      || die "not a backup's name: ${backup}"
    newest="${backup}"$'\n'"${newest}"
  done
  delete=$(printf '%s' "${newest}" | outdated "${keep}")
  [[ -n ${delete} ]] || return 0
  while IFS= read -r backup; do
    rm -- "${directory}/${backup}"
  done <<<"${delete}"
}

if [[ ${BASH_SOURCE[0]:-$0} == "$0" ]]; then
  main "$@"
  exit
fi
```

The last four lines let a test source the script, and `exit` keeps lines that are added during a run from being run. It runs in 3.2; for the floor of 4.4 put [the check](platforms.md#the-floor) above `set` and `shopt -s inherit_errexit` below it.

## Where strict mode does not look

- Write one command a line. `a && b` does not stop the script when `a` fails, and `[[ … ]] && cmd` as the last line of a function ends it: use `if`.
- `set -e` is off in a function called in `if`, `while`, `!`, `&&` or `||`, in all it calls, and in a `$(…)` or `( )` there, whatever it sets itself. To go on after a function that failed, call it so:

```bash
failed=0
for job in "${jobs[@]}"; do
  set +e
  (set -e && pack "${job}")
  status=$?
  set -e
  ((status == 0)) || failed=1
done
exit "${failed}"
```

- `set -e` is off inside `$(…)`: put `shopt -s inherit_errexit` below `set`. Where 3.2 has to run the script too, leave that out and write each one as `x=$(set -e && f)`. ShellCheck is silent about it under `pipefail`.
- Assign a substitution on a line of its own, `x=$(f)`, after `local x`: in `use "$(f)"`, `local x=$(f)` and `[[ $(f) == … ]]` a `die` inside ends the subshell only.
- Do not loop at the end of a pipe: its variables are lost, without a report under `pipefail`. `done < <(find …)` hides that `find` failed. Read a file or `<<<"${text}"`, and test the text first, since an empty one still gives one empty line.
- Under `pipefail` a reader that stops early, `head -n 1` or `grep -q`, fails the pipe with 141. Let it read a file or `<<<"${text}"`.
- Match the one status you expect: `grep` returns 1 for no match and 2 for an error, so `n=$(grep -c x "${file}") || (($? == 1)) || exit`. `|| true` and `2>/dev/null` hide every failure.
- Keep the status of a command with `cmd || { status=$?; … }`; after `if ! cmd` it is 0. Count with `i=$((i + 1))`, since `((i++))` fails at 0, and check `(($# >= 2))` before `shift 2`.
- Collect `pids+=("$!")` and call `wait "${pid}" || failed=1` for each: a bare `wait` succeeds whatever failed. Kill what still runs in the `EXIT` trap, `kill ${pids[@]+"${pids[@]}"} 2>/dev/null || :`; it reaches the job, not what a function runs, so let the function end in `exec curl …`.

## Files and streams

- Loop over the files of one folder by `./*`. Under `shopt -s nullglob` fill an array and test its length: without it a glob that matches nothing stays as text, and with it `ls *.none` lists everything.
- Read the files of a tree from a file, which stops the script before its first effect when `find` fails. The descriptor 3 keeps a command in the loop from eating the list:

```bash
list=$(mktemp)
trap 'rm -f -- "${list}"' EXIT
find "${source}" -type f -print0 >"${list}"
while IFS= read -r -d '' file <&3; do
  archive "${file}"
done 3<"${list}"
```

- For lines, add `|| [[ -n ${line} ]]` after `read`, or a last line without a newline is lost.
- Replace a file by a whole one beside it, so that a run that is cut off leaves the old one: `render >"${target}.new"`, then `mv -f -- "${target}.new" "${target}"`. One that may be a link or has a mode of its own:

```bash
# Replaces the file $1 by standard input.
replace() {
  local target=$1 tmp
  if [[ -e ${target} ]]; then target=$(realpath -- "${target}"); fi
  tmp=$(mktemp "${target}.XXXXXX")
  if [[ -e ${target} ]]; then
    cp -p -- "${target}" "${tmp}"
  else
    chmod +r "${tmp}"
  fi
  cat >"${tmp}"
  mv -f -- "${tmp}" "${target}"
}
```

- Give it finished text, `text=$(render)` and then `replace "${conf}" <<<"${text}"`: at the end of a pipe it puts half an output in place when `render` fails.
- Trap `EXIT` alone; it also runs on a signal, while a trap on `INT` or `TERM` lets the script go on. Trap right after the creation, once per script or subshell, on a variable that is not `local`. End a function in the trap by `return 0`: a bare `return` hands on the status of the script in 5.2, and `set -e` stops the cleanup. A loop that goes on after a failure also needs `trap 'exit 130' INT`: `rsync` answers Ctrl-C with a status of its own, and the loop takes the next one.
- Create what may exist only once with a call that fails if it exists, `mkdir`, not `[[ -e … ]]` first. A directory as a lock stays when its script is killed: take [one that ends with the process](platforms.md#a-lock).
- Delete with `rm -rf -- "${dir:?}"`, and only what the script made or parsed.
- Keep a list in an array and expand it as `"${files[@]}"`, not in a string with blanks.
- Print with `printf '%s\n'`: `echo` swallows `-n`.
- Retry a command with a list of pauses that ends in an empty one, and die there. A loop of `cmd && break || sleep 2` succeeds after the last failure.
- Make a file for a secret under `umask 077`, pass the secret on standard input, not as an argument, and turn `set -x` off around it.

## What a script inherits

- Find its own files by `self=$(realpath -- "${BASH_SOURCE[0]}")` and `${self%/*}`. Write `cd ./lib`: an exported `CDPATH` sends `cd lib` elsewhere.
- Clear Git's variables before working on another repository, `for name in $(git rev-parse --local-env-vars); do unset "${name}"; done`: in a hook `GIT_DIR` wins over `git -C`.
- A file meant for `source` sets no options, starts with `# shellcheck shell=bash`, and only defines functions. Source it with a slash, `source ./lib.sh`.
- Quote a variable inside a replacement, `${text/x/"${new}"}`: since 5.2 an unquoted `&` stands for the match.

## Lints

- Put an exception directly above its command as `# shellcheck disable=SC2086 # reason`; the reason needs its own `#`. Keep it below the script's first command: above it, it holds for the whole file.

## Tests

- Source the script and call its decisions with plain values. Its strict mode comes along: test a refusal with the block of `set +e` above.
- Run the rest as `env -i HOME="${box}" PATH="${box}/bin:/usr/bin:/bin" "${BASH}" script`, with a stand-in for each outside tool in `${box}/bin`, one of which fails, and in each Bash the script is for.
- Test with a name that holds a blank, a newline and a leading dash, with an empty folder, and with a second run after one that was cut off.
