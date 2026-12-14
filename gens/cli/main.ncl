let gens = import gens in
{
  scrut =
    gens.defaults {
      dir = "tests/scrut",
      file = "fixture-shell",
      environment = {},
      fixtures = {},
    }
    & {
      dir | doc "The directory of the project's scrut suites, which the shell joins",
      file
        | doc m%"
          The shell's file name in `dir`, which a document names in its frontmatter:
          `shell: tests/scrut/fixture-shell`
        "%,
      environment
        | doc m%"
          Variables the shell exports before each block, by name, in name order; a value is
          expanded in double quotes, so `HOME = "$PWD/home"` reads the suite's directory
        "%,
      fixtures
        | doc m%"
          Commands the shell runs before each block, by name, in name order; each runs before
          every block, so one that builds a fixture checks for it first:
          `[ -d core ] || git init -q core`
        "%,
      shell
        | doc "The shell's text, written whole to `dir`/`file`"
        | default
        =
          let exports =
            scrut.environment
            |> std.record.to_array
            |> std.array.map (fun { field, value } => "export %{field}=\"%{value}\"")
          in
          let lines = exports @ std.record.values scrut.fixtures @ ["exec /bin/bash \"$@\""] in
          (import "fixture-shell.sh" as 'Text) ++ std.string.join "\n" lines ++ "\n",
      outputs = { "%{scrut.dir}/%{scrut.file}" = scrut.shell },
    },
}
