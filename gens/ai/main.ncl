let gens = import gens in
let pins = import "mise.toml" in
let quote = fun text => "#\"%{text}\"#" in
let escape = fun path => std.string.replace "." "\\." path in
{
  henia =
    gens.defaults (import "henia.toml")
    & {
      outputs | not_exported = {
        "henia.toml" =
          let freeze_hooks = fun harness =>
            let config = std.record.get_or "config" {} harness in
            if std.record.has_field "hooks" config then
              let hooks = config.hooks |> std.record.map (fun _event => gens.freeze) in
              std.record.update "config" (std.record.update "hooks" hooks config) harness
            else
              harness
          in
          let harness = henia.harness |> std.record.map (fun _name => freeze_hooks) in
          std.record.update "harness" harness henia,
      },
    },

  fas = {
    guides
      | doc m%"
        The loqui guide an agent reads before it edits a language's files, by language: the
        language's `title`, the guide's `path` in the loqui skill, and a regex its `files` match;
        each language package adds its own
      "%
      | { _ | { title | String, path | String, files | String } }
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
        let managed =
          fas.managed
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
          	when: hook.#PreToolUse & (tool.#Edit | tool.#Write) & {tool_input: file_path: =~%{quote "(^|/)(%{managed})"}}
          	then: deny: {
          		rule_id:  "loqui-gens-managed"
          		reason:   "Written by gens: override the value in gens.ncl, then run `gens sync`."
          		severity: "HIGH"
          	}
          }
        "%
        in
        let guide_rules =
          fas.guides
          |> std.record.to_array
          |> std.array.map (fun entry => guide entry.field entry.value)
        in
        std.string.join "\n\n" ([header, managed_rule] @ guide_rules) ++ "\n",

    outputs = { ".fas/rules/loqui/loqui.cue" = fas.rules },
  },

  mise = gens.defaults { tools = pins.tools },

  hk.hooks =
    gens.defaults {
      pre-commit.steps.fas-vet = { glob = [".fas/**"], check = "fas vet --config .fas/rules" },
      post-checkout.steps.henia = { check = "henia sync" },
      post-merge.steps.henia = { check = "henia sync" },
    },
}
& (import "../git/hk/main.ncl")
