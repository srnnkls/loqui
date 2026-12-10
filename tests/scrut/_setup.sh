# shellcheck shell=bash

# gens's core library comes from a gens checkout next to this one unless GENS_SRC names another.
gens_src=$(cd "${GENS_SRC:-$TESTDIR/../../../gens}" && pwd -P)
registry=$(cd "$TESTDIR/../.." && pwd -P)
version=$(gens --version | sed 's/^gens //')

# phora's git mirrors and gens' store of registries stay inside the test directory.
export XDG_CACHE_HOME="$PWD/.cache"
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=loqui GIT_AUTHOR_EMAIL=loqui@example.com GIT_COMMITTER_NAME=loqui GIT_COMMITTER_EMAIL=loqui@example.com

# gens's core library, fetched from a local repository holding it at the running gens's tag.
export GENS_CORE_GIT="$PWD/gens-git"
mkdir -p "$GENS_CORE_GIT"
git -C "$gens_src" archive "v$version" core | tar -x -C "$GENS_CORE_GIT"
git -C "$GENS_CORE_GIT" init -q -b main
git -C "$GENS_CORE_GIT" add core
git -C "$GENS_CORE_GIT" commit -qm "core"
git -C "$GENS_CORE_GIT" tag "v$version"

# macOS reports the tempdir under /private; collapse both forms to <ROOT>.
normalize() {
	sed -e "s#${registry}#<REGISTRY>#g" -e "s#/private${PWD}#<ROOT>#g" -e "s#${PWD}#<ROOT>#g" -e "s/\"v${version}\"/\"v<version>\"/g"
}

run() {
	"$@" 2>&1 | normalize
	return "${PIPESTATUS[0]}"
}

# Counts a sync's outcomes per file.
outcomes() {
	awk -F'[#:] ' '{ split($1, unit, "#"); split($2, outcome, " "); print unit[1], outcome[1] }' | sort | uniq -c
}

# A project directory holding a gens.ncl that merges loqui's rust package and the record given.
project() {
	mkdir -p "$PWD/$1"
	printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.rust\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" }, cargo.package.repository = "https://github.com/adavos/demo" }\n& {\n%s\n}\n' "${2:-}" >"$PWD/$1/gens.ncl"
}

# A Go module directory holding go.mod and a gens.ncl that merges loqui's go package and the record given.
go_project() {
	mkdir -p "$PWD/$1"
	printf 'module example.com/%s\n\ngo 1.27\n' "${1##*/}" >"$PWD/$1/go.mod"
	printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.go\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n& {\n%s\n}\n' "${2:-}" >"$PWD/$1/gens.ncl"
}

crate() {
	mkdir -p "$PWD/$1/src"
	printf '[package]\nname = "%s"\nversion = "0.1.0"\n' "${1##*/}" >"$PWD/$1/Cargo.toml"
}

gens_sync() {
	run gens -C "$PWD/$1" sync --registry loqui="$registry" "${@:2}"
}

gens_explain() {
	run gens -C "$PWD/$1" explain "$2"
}

# A git repository holding the loqui registry at its root.
loqui_repo() {
	loqui_git="$PWD/loqui-git"
	mkdir -p "$loqui_git"
	cp "$registry/gens.ncl" "$loqui_git/"
	for package in common bash elisp forge go python rust zig; do
		mkdir -p "$loqui_git/$package"
		cp -R "$registry/$package/gens" "$loqui_git/$package/gens"
	done
	git -C "$loqui_git" init -q -b main
	git -C "$loqui_git" add .
	git -C "$loqui_git" commit -qm "loqui"
}

# The registry's current commit and the core's, in full or abbreviated.
commits() {
	core=$(git -C "$GENS_CORE_GIT" rev-parse HEAD)
	head=$(git -C "$loqui_git" rev-parse HEAD)
	sed -e "s/${head}/<head>/g" -e "s/${head:0:7}/<head>/g" -e "s/${core}/<core>/g" -e "s/${core:0:7}/<core>/g"
}

# A committed copy of this checkout, as henia reads a package, and a project depending on it.
loqui_package() {
	loqui_pkg="$PWD/loqui-pkg"
	mkdir -p "$loqui_pkg"
	git -C "$registry" ls-files --cached --others --exclude-standard -- skills common bash elisp go python rust zig henia.toml |
		rsync -a --files-from=- "$registry/" "$loqui_pkg/"
	git -C "$loqui_pkg" init -q -b main
	git -C "$loqui_pkg" add skills common bash elisp go python rust zig henia.toml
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
