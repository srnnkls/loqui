# shellcheck shell=bash

registry=$(cd "$TESTDIR/../.." && pwd -P)
version=$(gens --version | sed 's/^gens //')

# mise reads only the test project's config, from directories of the test's own: the user's global
# config, tools and shims never resolve, install or run, so a tool missing here stays missing.
mise() {
	local path empty="$PWD/.mise/empty.toml"
	path=$(printf '%s' "$PATH" | tr ':' '\n' | grep -vE '/mise/(shims|command-wrappers)' | paste -sd: -)
	mkdir -p "$PWD/.mise" && : >"$empty"
	env PATH="$path" \
		MISE_GLOBAL_CONFIG_FILE="$empty" MISE_SYSTEM_CONFIG_FILE="$empty" \
		MISE_CONFIG_DIR="$PWD/.mise/config" MISE_DATA_DIR="$PWD/.mise/data" \
		MISE_CACHE_DIR="$PWD/.mise/cache" MISE_STATE_DIR="$PWD/.mise/state" \
		MISE_AUTO_INSTALL=false MISE_EXEC_AUTO_INSTALL=false MISE_NOT_FOUND_AUTO_INSTALL=false \
		MISE_TASK_RUN_AUTO_INSTALL=false \
		mise "$@"
}

export GIT_AUTHOR_NAME=loqui GIT_AUTHOR_EMAIL=loqui@example.com GIT_COMMITTER_NAME=loqui GIT_COMMITTER_EMAIL=loqui@example.com

# macOS reports the tempdir under /private; collapse both forms to <ROOT>.
normalize() {
	sed -e "s#${registry}#<REGISTRY>#g" -e "s#/private${PWD}#<ROOT>#g" -e "s#${PWD}#<ROOT>#g" -e "s/\"v${version}\"/\"v<version>\"/g"
}

run() {
	"$@" 2>&1 | normalize
	return "${PIPESTATUS[0]}"
}

# The hooks a project's hk.pkl embeds, as JSON.
hooks() {
	sed -e '1,/^local data = ###"""$/d' -e '/^"""###$/,$d' "$1/hk.pkl"
}

# The tools a project pins whose names match the pattern, as JSON.
pins() {
	yq -p toml -o json '.tools' "$1/mise.toml" | jq -c --arg pattern "$2" 'with_entries(select(.key | test($pattern)))'
}

# Counts a sync's outcomes per file.
outcomes() {
	awk -F'[#:] ' '{ split($1, unit, "#"); split($2, outcome, "[ ,]"); print unit[1], outcome[1] }' | sort | uniq -c
}

# A project directory holding a gens.ncl that merges loqui's rust package and the record given.
project() {
	mkdir -p "$PWD/$1"
	printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci & loqui.rust\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" }, cargo.package.repository = "https://github.com/adavos/demo" }\n& {\n%s\n}\n' "${2:-}" >"$PWD/$1/gens.ncl"
}

# A Go module directory holding go.mod and a gens.ncl that merges loqui's go package and the record given.
go_project() {
	mkdir -p "$PWD/$1"
	printf 'module example.com/%s\n\ngo 1.27\n' "${1##*/}" >"$PWD/$1/go.mod"
	printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci & loqui.go\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n& {\n%s\n}\n' "${2:-}" >"$PWD/$1/gens.ncl"
}

# Copies the project in fixtures/$1 into the directory $2, over what it holds.
load() {
	mkdir -p "$PWD/$2" && cp -R "$TESTDIR/fixtures/$1/." "$PWD/$2"
}

crate() {
	mkdir -p "$PWD/$1/src"
	printf '[package]\nname = "%s"\nversion = "0.1.0"\n' "${1##*/}" >"$PWD/$1/Cargo.toml"
}

gens_sync() {
	run gens -C "$PWD/$1" sync --registry loqui="$registry" "${@:2}"
}

gens_trace() {
	run gens -C "$PWD/$1" trace --registry loqui="$registry" "$2"
}

# A git repository holding the loqui registry at its root.
loqui_repo() {
	loqui_git="$PWD/loqui-git"
	mkdir -p "$loqui_git"
	cp "$registry/gens.ncl" "$loqui_git/"
	cp -R "$registry/gens" "$loqui_git/gens"
	git -C "$loqui_git" init -q -b main
	git -C "$loqui_git" add .
	git -C "$loqui_git" commit -qm "loqui"
}

# The registry's current commit, in full or abbreviated.
commits() {
	head=$(git -C "$loqui_git" rev-parse HEAD)
	sed -e "s/${head}/<head>/g" -e "s/${head:0:7}/<head>/g"
}

# A committed copy of this checkout, as henia reads a package, and a project depending on it.
loqui_package() {
	loqui_pkg="$PWD/loqui-pkg"
	mkdir -p "$loqui_pkg"
	git -C "$registry" ls-files --cached --others --exclude-standard -- skills gens guides henia.toml .henia |
		rsync -a --files-from=- "$registry/" "$loqui_pkg/"
	git -C "$loqui_pkg" init -q -b main
	git -C "$loqui_pkg" add skills gens guides henia.toml .henia
	git -C "$loqui_pkg" commit -qm "loqui"
	# henia keeps a project's packages under its data directory; this one stays in the test's.
	export XDG_DATA_HOME="$PWD/.data"
	consumer="$PWD/consumer"
	mkdir -p "$consumer"
	git -C "$consumer" init -q -b main
	(cd "$consumer" && henia add loqui --path "$loqui_pkg" >/dev/null 2>&1)
}

henia_show() {
	(cd "$consumer" && henia show --project . "$@")
}
