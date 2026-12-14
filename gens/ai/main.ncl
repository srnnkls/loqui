let gens = import gens in
let pins = import "mise.toml" in
let quote = fun text => "#\"%{text}\"#" in
let escape = fun path => std.string.replace "." "\\." path in
{
  ai = {
    henia = gens.defaults (import "henia.toml"),

    fas = {
      guides
        | doc m%"
          The loqui guide an agent reads before it edits a language's files, by language: the
          language's `title`, the guide's `path` in the loqui skill, and a regex its `files` match;
          a guide's rule joins the rules once the project merges the language's package
        "%
        | { _ | { title | String, path | String, files | String } }
        | default
        = {
          bash = { title = "Bash", path = "guides/bash/README.md", files = "\\.(sh|bash)$" },
          elisp = { title = "Emacs Lisp", path = "guides/elisp/README.md", files = "\\.el$" },
          go = { title = "Go", path = "guides/go/README.md", files = "\\.go$" },
          python = { title = "Python", path = "guides/python/README.md", files = "\\.pyi?$" },
          rust = { title = "Rust", path = "guides/rust/README.md", files = "\\.rs$" },
          zig = { title = "Zig", path = "guides/zig/README.md", files = "\\.zig$" },
        },
      managed
        | doc m%"
          The paths gens writes whole, which an agent may not edit: a file, or a directory as `dir/`
        "%
        | Array String
        | default
        = ["hk.pkl", "gens.lock", ".gens/", ".loqui/"],
      rules
        | doc "The fas rules loqui writes into .fas/rules/loqui/, as CUE text"
        | default
        =
          let header = import "header.cue" as 'Text in
          let managed =
            ai.fas.managed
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
            ai.fas.guides
            |> std.record.filter (fun language _ => std.record.has_field language hk.layers)
            |> std.record.to_array
            |> std.array.map (fun entry => guide entry.field entry.value)
          in
          std.string.join "\n\n" ([header, managed_rule] @ guide_rules) ++ "\n",
    },

    outputs = {
      "henia.toml" =
        let freeze_hooks = fun harness =>
          let config = std.record.get_or "config" {} harness in
          if std.record.has_field "hooks" config then
            let hooks = config.hooks |> std.record.map (fun _event => gens.freeze) in
            std.record.update "config" (std.record.update "hooks" hooks config) harness
          else
            harness
        in
        let harness = ai.henia.harness |> std.record.map (fun _name => freeze_hooks) in
        std.record.update "harness" harness ai.henia,
      ".fas/rules/loqui/loqui.cue" = ai.fas.rules,
    },
  },

  mise = gens.defaults { tools = pins.tools },

  hk.layers.ai =
    gens.defaults {
      fast.fas-vet = { glob = [".fas/**"], check = "fas vet --config .fas/rules" },
    },

  hk.hooks =
    gens.defaults {
      post-checkout.steps.henia = { check = "henia sync" },
      post-merge.steps.henia = { check = "henia sync" },
    },
}
