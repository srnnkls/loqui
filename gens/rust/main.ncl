let gens = import gens in
let seeded = fun record =>
  record
  |> std.record.to_array
  |> std.array.fold_left
    (fun marked { field, value } => marked & { "%{field}" | gens.Seed = value })
    {}
in
let dist_workspace = import "dist/dist-workspace.toml" in
let package_name = fun manifest => (std.deserialize 'Toml gens.glob."**/Cargo.toml"."%{manifest}").package.name in
# Every package tags `v{{ version }}`, so a workspace shipping a binary releases only its binaries;
# a library member releasing beside them would take the tag first.
let libraries =
  let layout = gens.facts.cargo in
  if layout.binaries == [] then
    []
  else
    layout.members
    |> std.array.filter (fun manifest => !(std.array.elem manifest layout.binaries))
    |> std.array.map (fun manifest => { name = package_name manifest, release = false })
in
let pins = import "mise.toml" in
let Crate = {
  core
    | doc "Whether the crate is pure: checked by `rust-core` and built without `std`"
    | Bool
    | default
    = false,
  dependencies | { _ | { .. } } | default = {},
  dev-dependencies | { _ | { .. } } | default = {},
}
in
let joined = fun names => std.string.join ", " names in
let binaries = std.array.map package_name gens.facts.cargo.binaries in
let cores_of = fun crates => std.record.fields crates |> std.array.filter (fun name => crates."%{name}".core) in
let shells_of = fun crates =>
  binaries
  |> std.array.filter (fun name =>
    std.record.has_field name crates
    && std.array.any (fun used => crates."%{used}".core) (std.record.fields crates."%{name}".dependencies)
  )
in
let packages = fun names => names |> std.array.map (fun name => "-p %{name}") |> std.string.join " " in
let clippy_on = fun names options lints =>
  let flag = { allow = [], warn = ["-W"], deny = ["-D"], forbid = ["-F"] } in
  let levels =
    lints
    |> std.record.to_array
    |> std.array.flat_map (fun { field = lint, value = level } =>
      flag."%{level}" |> std.array.map (fun set => "%{set} clippy::%{lint}")
    )
  in
  std.string.join " " (["cargo clippy", packages names] @ options @ ["--no-deps -- -D warnings"] @ levels)
in
# A Clippy list as a project writes it: plain, frozen, or keyed by path.
let entries_of = fun held =>
  held
  |> match {
    'Freeze list => list,
    'Keyed { tables, .. } =>
      tables |> std.record.to_array |> std.array.map (fun { field, value } => value & { path = field }),
    list => list,
  }
in
let path_of = fun entry => if std.is_string entry then entry else entry.path in
# The project's own Clippy policy with the entries only a core is held to.
let core_policy = fun clippy =>
  let core = import "core/clippy.toml" in
  let extended = fun list =>
    let held = entries_of clippy."%{list}" in
    let paths = std.array.map path_of held in
    let all = held @ std.array.filter (fun path => !(std.array.elem path paths)) core."%{list}" in
    if std.array.all std.is_string all then all else gens.freeze all
  in
  let macros =
    std.record.get_or "disallowed-macros" [] clippy
    |> entries_of
    |> std.array.map (fun entry =>
      {
        field = path_of entry,
        value = if std.is_string entry then {} else std.record.remove "path" entry,
      }
    )
    |> std.record.from_array
  in
  (clippy |> std.record.filter (fun name _held => name != "outputs" && !(std.record.has_field name core)))
  & {
    disallowed-methods = extended "disallowed-methods",
    disallowed-types = extended "disallowed-types",
    disallowed-macros = macros & core.disallowed-macros,
  }
in
# Each crate's dependents, by dependencies and dev-dependencies alike, since cargo-deny's wrappers
# count both; a crate nobody uses wraps itself, as no wrappers bans it outright.
let crate_bans = fun crates =>
  std.record.fields crates
  |> std.array.fold_left
    (fun bans name =>
      let dependents =
        std.record.fields crates
        |> std.array.filter (fun user =>
          std.record.has_field name crates."%{user}".dependencies
          || std.record.has_field name crates."%{user}".dev-dependencies
        )
      in
      bans & { "%{name}".wrappers | default = if dependents == [] then [name] else dependents }
    )
    {}
in
# Each member's dependencies and dev-dependencies on other members, written into its manifest,
# once every member has an entry and every name is a member.
let crate_manifests = fun crates =>
  let manifests =
    gens.facts.cargo.members
    |> std.array.map (fun manifest => { field = package_name manifest, value = manifest })
    |> std.record.from_array
  in
  let named =
    std.record.fields crates
    @ (
      crates
      |> std.record.values
      |> std.array.flat_map (fun edges => std.record.fields edges.dependencies @ std.record.fields edges.dev-dependencies)
    )
  in
  let strangers =
    named
    |> std.array.fold_left (fun seen name => if std.array.elem name seen then seen else seen @ [name]) []
    |> std.array.filter (fun name => !(std.record.has_field name manifests))
  in
  let open = std.record.fields manifests |> std.array.filter (fun name => !(std.record.has_field name crates)) in
  let impure =
    cores_of crates
    |> std.array.flat_map (fun name =>
      std.record.fields crates."%{name}".dependencies
      |> std.array.filter (fun used => !crates."%{used}".core)
      |> std.array.map (fun used => "the core %{name} depends on %{used}, which is no core")
    )
  in
  let built = cores_of crates |> std.array.filter (fun name => std.array.elem name binaries) in
  let entries = fun edges => std.record.map (fun _name entry => gens.freeze ({ workspace = true } & entry)) edges in
  let section = fun name edges => if edges == {} then {} else { "%{name}" = entries edges } in
  if strangers != [] then
    std.fail_with "cargo.crates: no workspace member is named %{joined strangers}"
  else if open != [] then
    std.fail_with "cargo.crates: no entry for the member %{joined open}; one using no other member takes `{}`"
  else if impure != [] then
    std.fail_with "cargo.crates: %{std.array.first impure}"
  else if built != [] then
    std.fail_with "cargo.crates: the core %{std.array.first built} builds a binary"
  else
    crates
    |> std.record.to_array
    |> std.array.map (fun { field = name, value = edges } =>
      {
        field = manifests."%{name}",
        value = section "dependencies" edges.dependencies & section "dev-dependencies" edges.dev-dependencies,
      }
    )
    |> std.array.filter (fun manifest => manifest.value != {})
    |> std.record.from_array
in
{
  cargo =
    gens.defaults {
      lints = import "lints.toml",
      core.lints = (import "core/lints.toml").core,
      shell.lints = (import "core/lints.toml").shell,
      package.edition = "2024",
      workspace.resolver = "3",
      profile.dist = { inherits = "release", lto = "thin" },
    }
    & {
      package.rust-version | default =
        mise.tools.rust.version
        |> std.string.split "."
        |> std.array.slice 0 2
        |> std.string.join ".",
      package.repository
        | doc "The repository's https URL, which cargo-dist and crates.io link to"
        | String
        | optional
        | gens.Init
        | default
        = gens.host.git.repository,
      package.license | default = license.spdx,
      crates
        | doc "The workspace's crates by package name, each with the members it may use, in `dependencies` and `dev-dependencies`, and `core = true` for a pure one"
        | { _ | Crate }
        | default
        = {},
      outputs =
        (if crates == {} then {} else crate_manifests crates)
        & {
          "Cargo.toml" =
            {
              lints = cargo.lints,
              package = cargo.package,
              workspace = cargo.workspace,
              profile = cargo.profile,
            }
            # A license granting none keeps the crates off every registry, unless the project
            # names one.
            & (if license.private then { package.publish | default = false } else {}),
          "rust-toolchain.toml" = {
            toolchain =
              {
                channel = mise.tools.rust.version,
                components = mise.tools.rust.components,
              }
              & (if cores_of cargo.crates == [] then {} else { targets = mise.tools.rust.targets }),
          },
        },
    },

  rustfmt =
    gens.defaults (import "rustfmt.toml")
    & { outputs | not_exported = { "rustfmt.toml" = rustfmt } },

  clippy =
    gens.defaults (import "clippy.toml")
    & { outputs | not_exported = { "clippy.toml" = clippy } },

  clippy-core =
    gens.defaults (core_policy clippy)
    & {
      disallowed-macros | gens.Keyed "path",
      outputs
        | not_exported
        = if cores_of cargo.crates == [] then {} else { "lints/core/clippy.toml" = clippy-core },
    },

  cargo-deny =
    gens.defaults (import "deny.toml")
    & {
      bans.deny | gens.Keyed "crate" | optional,
      outputs | not_exported = { "deny.toml" = cargo-deny },
    }
    & (if cargo.crates == {} then {} else { bans.deny = crate_bans cargo.crates }),

  release-plz =
    gens.defaults {
      changelog = import "cliff.toml" as 'Text,
      workflow = import "release-plz.yml" as 'Text,
    }
    & {
      outputs = {
        "release-plz.toml"
          | gens.Seed
          =
            (import "release-plz.toml")
            & (if libraries == [] then {} else { package = gens.freeze libraries }),
        "cliff.toml" = release-plz.changelog,
        ".github/workflows/release-plz.yml" = release-plz.workflow,
      },
    },

  cargo-dist =
    (
      if gens.facts.cargo.binaries != [] then
        {
          workspace | default = seeded dist_workspace.workspace,
          dist
            | default
            =
              seeded dist_workspace.dist
              & { cargo-dist-version = mise.tools.cargo-dist }
              # cargo-dist builds a package Cargo keeps unpublished only when told to.
              & (
                let publish = std.record.get_or "publish" true cargo.outputs."Cargo.toml".package in
                if publish == false then { dist = true } else {}
              ),
        }
      else
        {}
    )
    & { outputs | not_exported = { "dist-workspace.toml" = cargo-dist } },

  mise =
    gens.defaults { tools = pins.tools }
    & { tasks."test:cargo" | default = pins.tasks."test:cargo" }
    & (if cores_of cargo.crates == [] then {} else { tools.rust.targets | default = ["wasm32v1-none"] }),

  license.spdx | String,
  license.private | Bool,

  fas.guides.rust =
    gens.defaults { title = "Rust", path = "guides/rust/README.md", files = "\\.rs$" },

  hk.hooks =
    let rust_glob = ["**/*.rs", "**/Cargo.toml", "Cargo.lock"] in
    let cores = cores_of cargo.crates in
    let shells = shells_of cargo.crates in
    gens.defaults {
      pre-commit.steps = {
        rust-fmt = { glob = rust_glob, check = "cargo fmt --all --check", fix = "cargo fmt --all" },
        rust-clippy = {
          glob = rust_glob,
          check = "cargo clippy --workspace --all-targets -- -D warnings",
        },
        # A workspace without a binary has no dist-workspace.toml and no cargo-dist.
        rust-dist = {
          glob = [
            "dist-workspace.toml",
            "**/Cargo.toml",
            ".github/workflows/release.yml",
            "mise.toml",
          ],
          depends = "gens",
          check = "test ! -f dist-workspace.toml || dist generate --check",
          fix = "test ! -f dist-workspace.toml || dist generate",
        },
      },
      check.steps.rust-deny = {
        glob = ["**/Cargo.toml", "Cargo.lock", "deny.toml"],
        check = "cargo deny --all-features check",
      },
    }
    & (
      if cores == [] then
        {}
      else
        gens.defaults {
          pre-commit.steps.rust-core = {
            glob = rust_glob,
            check = "CLIPPY_CONF_DIR=lints/core " ++ clippy_on cores ["--lib"] cargo.core.lints,
          },
          check.steps.rust-core-build = {
            glob = rust_glob,
            check = "cargo build %{packages cores} --target wasm32v1-none",
          },
        }
    )
    & (
      if shells == [] then
        {}
      else
        gens.defaults { pre-commit.steps.rust-shell = { glob = rust_glob, check = clippy_on shells [] cargo.shell.lints } }
    )
    & (
      if mise.tasks."test:cargo" == {} then
        {}
      else
        gens.defaults { check.steps.rust-test = { glob = rust_glob, check = "mise run test:cargo" } }
    ),

  # Incremental artifacts only pile up where a build runs once and target/ is kept.
  github-actions.workflow.jobs.gate.env.CARGO_INCREMENTAL | default = "0",

  github-actions.setup.rust-cache
    | default
    = {
      uses = "Swatinem/rust-cache@d1527c8f67ef9af357290475d4af4b0fab8f12e0",
      "if" = "runner.environment == 'github-hosted'",
    },
}
& (import "../git/hk/main.ncl")
