let gens = import gens in
let hooks_by_harness = import "hooks.toml" in
let quote = fun text => "#\"%{text}\"#" in
let escape = fun path => std.string.replace "." "\\." path in
{
  inputs
    | { harnesses }
    = {
      harnesses
        | doc "The harnesses that run fas, `claude` and `codex`; loqui.agents fills it from agents.harnesses"
        | Array String,
    },

  mise = gens.defaults (import "mise.toml"),

  hooks
    | doc "The hooks that run fas, by harness, as the harness's settings hold them"
    =
      gens.defaults (
        inputs.harnesses
        |> std.array.map (fun harness => { field = harness, value = hooks_by_harness."%{harness}" })
        |> std.record.from_array
      ),

  guides
    | doc m%"
      The loqui guide an agent reads before it edits a language's files, by language: the
      language's `title`, the guide's `path` in the loqui skill, and a regex its `files` match;
      each language package adds its own
    "%
    | { _ | { title | String, path | String, files | String } }
    | default
    = {},

  managed
    | doc m%"
      The paths gens writes whole, which an agent may not edit: a file, or a directory as `dir/`
    "%
    | Array String
    | default
    = ["hk.pkl", "gens.lock", ".gens/"],

  rules
    | doc "The fas rules loqui writes into .fas/rules/loqui/, as CUE text"
    | default
    =
      let header = import "header.cue" as 'Text in
      let managed_paths =
        managed
        |> std.array.map (fun path =>
          if std.string.is_match "/$" path then escape path else "%{escape path}$"
        )
        |> std.string.join "|"
      in
      let guide = fun language entry =>
        m%"
          loqui_guide_%{std.string.replace "-" "_" language}: {
          	when: hook.#PreToolUse & (tool.#Edit | tool.#Write) & {tool_input: file_path: =~%{quote entry.files}}
          	then: inject: {
          		rule_id: "loqui-guide-%{language}"
          		channel: "agent"
          		text:    "%{entry.title}: follow the loqui guide, `henia show loqui/%{entry.path}`, before changing it."
          	}
          }
        "%
      in
      let managed_rule = m%"
        loqui_gens_managed: {
        	when: hook.#PreToolUse & (tool.#Edit | tool.#Write) & {tool_input: file_path: =~%{quote "(^|/)(%{managed_paths})"}}
        	then: deny: {
        		rule_id:  "loqui-gens-managed"
        		reason:   "Written by gens: override the value in gens.ncl, then run `gens sync`."
        		severity: "HIGH"
        	}
        }
      "%
      in
      let guide_rules =
        guides
        |> std.record.to_array
        |> std.array.map (fun entry => guide entry.field entry.value)
      in
      std.string.join "\n\n" ([header, managed_rule] @ guide_rules) ++ "\n",

  hk.hooks =
    if inputs.harnesses == [] then
      {}
    else
      gens.defaults {
        pre-commit.steps.fas-vet = { glob = [".fas/**"], check = "fas vet --config .fas/rules" },
      },

  outputs =
    if inputs.harnesses == [] then
      {}
    else
      {
        "mise.toml" = mise,
        ".fas/rules/loqui/loqui.cue" = rules,
      },
}
