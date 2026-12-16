let gens = import gens in
{
  scrut =
    gens.defaults {
      dir = "tests/scrut",
      file = "fixture",
      environment = {},
      fixtures = {},
    }
    & {
      dir | doc "The directory of the project's scrut suites, which the shell joins",
      file
        | doc m%"
          The shell's file name in `dir`, which a document names in its frontmatter:
          `shell: tests/scrut/fixture`
        "%,
      environment
        | doc m%"
          Variables the shell exports before each block, by name, in name order; a value is
          expanded in double quotes, so `HOME = "$PWD/home"` reads the document's working directory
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
          let lines = exports @ std.record.values scrut.fixtures @ ["exec \"${SCRUT_DEFAULT_SHELL:-/bin/bash}\" \"$@\""] in
          (import "fixture.sh" as 'Text) ++ std.string.join "\n" lines ++ "\n",
      outputs = {
        "%{scrut.dir}/%{scrut.file}" | gens.Executable = scrut.shell,
        "%{scrut.dir}/fixture.md"
          | gens.Seed
          = m%"
          ---
          shell: %{scrut.dir}/%{scrut.file}
          ---

          # The suite's shell

          Scrut runs each block of this document in the shell its frontmatter names,
          `%{scrut.dir}/%{scrut.file}`. The shell clears the variables git exports to its hooks, so
          a block run from a hook builds its repositories in its own directory, and gives the
          document a home of its own, `$TMPDIR/env`, so no block reads or writes the user's.

          ```scrut
          $ GIT_DIR=/nonexistent/.git GIT_WORK_TREE=/nonexistent "$TESTDIR/%{scrut.file}" -c 'git init -q && git rev-parse --git-dir'
          .git
          ```

          ```scrut
          $ echo "$HOME"
          */env (glob)
          ```

          "%,
      },
    },
}
