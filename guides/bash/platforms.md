---
paths: "**/*.sh, **/*.bash"
---

# Bash Versions and Platforms

macOS ships Bash 3.2 in `/bin` and BSD tools. `#!/usr/bin/env bash` takes a newer one only if it stands in `PATH`: under launchd or cron it does not.

## The floor

- Write for Bash 4.4 and say so below the shebang, before anything 3.2 cannot parse. Write for 3.2 where the script has to run on a Mac without another Bash.

```bash
((BASH_VERSINFO[0] * 100 + BASH_VERSINFO[1] >= 404)) || {
  echo "needs Bash 4.4" >&2
  exit 1
}
```

| Since | New |
| --- | --- |
| 4.0 | `declare -A`, `mapfile`, `globstar`, `${v^^}`, `{01..10}`, `&>>` |
| 4.2 | `[[ -v x ]]`, `printf '%(%F)T'`, `${a[-1]}` |
| 4.3 | `local -n`, `wait -n` |
| 4.4 | `inherit_errexit`, `mapfile -d ''`, `${v@Q}`, an empty `"${a[@]}"` under `set -u` |

`EPOCHSECONDS`, `wait -p` and `${ cmd; }` are newer still. In 3.2:

- expand an array that may be empty as `${a[@]+"${a[@]}"}`;
- fill an array in a loop with `lines+=("${line}")`, and change case with `tr '[:lower:]' '[:upper:]'`;
- end an assertion with `|| die`: a bare `[[ … ]]` or `(( … ))` that is false stops nothing;
- put a loop into a function and redirect the call, `each_job <<<"${text}"`: a redirect on a loop or a `{ }` that fails, for a missing file or a full disk, stops nothing;
- expect that `declare -A` fails and that every key then writes element 0;
- quote for a remote shell with `"$(printf '%q' "${file}")"`, since `${file@Q}` is an error;
- assign a replacement first, `x=${text/a/"${new}"}`: inside double quotes the inner ones stay in the text.

## The tools

| GNU only | On both |
| --- | --- |
| `sed -i 's/…/'` | `sed -i.bak`, or a new file and `mv` |
| `\+`, `\|`, `\s`, `\b` in `sed` | `sed -E`, `[[:space:]]`; macOS matches nothing and reports nothing |
| `\d`, `\s` in `[[ =~ ]]` | `[0-9]`, `[[:space:]]`; `[[:digit:]]` also takes `٣` |
| `date -d yesterday` | hand the date in; `date -v-1d` on macOS |
| `stat -c %s` | `wc -c <"${file}"` |
| `grep -P`, `grep -lZ` | `grep -E`, `grep -l --null` |
| `xargs -d '\n'` | `xargs -0` |
| `find -printf`, `find` without a path | `find . -exec … {} +`, which also fails when the command does |
| `head -n -1`, `tac`, `nproc` | `sed '$d'`, `getconf _NPROCESSORS_ONLN` |
| `timeout` | `curl --max-time`; `perl -e 'alarm shift; exec @ARGV' 10 cmd` |
| `flock` | [Perl](#a-lock) |
| `mktemp --suffix`, `X`s before a suffix | `mktemp -d` and a name inside it |
| `cp --reflink`, `install -D`, `ln -T`, `du -b` | `mkdir -p`, `ln -sfn` |
| `getopt` for long options | `while (($#))` with a `case` |

- `wc` prints blanks before the number on macOS: compare with `-eq`.
- Order and ranges depend on the locale: write `LC_ALL=C sort` and `[[:lower:]]`, since `[a-z]` can match `Q` before 5.0.
- `readlink -f`, `realpath`, `sha256sum`, `base64 -d`, `sort -V` and `xargs -r` work on both.

## A lock

This one ends with the script and the commands it started, also after `kill -9`, on both systems. Leave the file in place: deleting it lets two runs in.

```bash
exec 9>>"${lock}"
status=0
perl -MFcntl=:flock -e '
  open my $file, ">&=", 9 or die;
  flock $file, LOCK_EX | LOCK_NB or exit($!{EWOULDBLOCK} ? 1 : 2)' || status=$?
case ${status} in
  0) ;;
  1) die "already running" ;;
  *) die "cannot lock ${lock}" ;;
esac
```

Start what outlives the script with `9>&-`: a child that inherits the descriptor holds the lock.
