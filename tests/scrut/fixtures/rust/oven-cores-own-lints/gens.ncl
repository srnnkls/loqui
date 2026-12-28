let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.ci
& loqui.rust
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  cargo.package.repository = "https://github.com/adavos/demo",
  cargo.crates = {
    oven.dependencies.oven-heat = {},
    oven-heat = {
      core = true,
      dependencies.oven-dial = {},
    },
    oven-dial.core = true,
  },
  clippy.disallowed-types = loqui.rust.clippy.disallowed-types @ ["gix::Repository", "core::cell::Cell"],
  clippy.disallowed-macros = ["std::println"],
  cargo.core.lints.as_conversions = "allow",
  cargo.shell.lints.rest_pattern_accessible_field = "allow",
  clippy-core.disallowed-methods =
    loqui.rust.clippy-core.disallowed-methods
    |> std.array.filter (fun path => path != "str::split_at"),
}
