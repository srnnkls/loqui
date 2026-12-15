# Written by gens sync: what it wrote into each file, and where each value came from.
{
  ".github/workflows/ci.yml" = {
    record = {
      scheme = 'meros-1,
      entries = {
        "concurrency.cancel-in-progress" = { owned = "b5bea41b6c623f7c09f1bf24dcae58ebab3c0cdd90ad966bc43a45b44867e12b" },
        "concurrency.group" = { owned = "a54c088b6b140772bcd5d81f895caaa34f82a99be678dcf350ac4fd07ff47d69" },
        "jobs.gate.runs-on" = { owned = "143aa7b7add26b5b9dac6a97b3c390d5c93105c52bf6bb961bd28bc38176114a" },
        "jobs.gate.steps" = { owned = "8226e2acf3c0c3f2969702bae09ff8d677368f00cb83e7360db3f35bee86ae53" },
        "jobs.gate.strategy" = { owned = "e458be59f2fbac89387195b0c55a2f10e06439d7b5c79610ba488d4ffc05e6b7" },
        "jobs.gate.timeout-minutes" = { owned = "e629fa6598d732768f7c726b4b621285f9c3b85303900aa912017db7617d8bdb" },
        name = { owned = "ef173e6ef1eadabebf697a84c0c819b54cd6176f87a2d15098eb6316e5d84b12" },
        on = { owned = "8a324c0626f6d862860cca96e075031faea73ddbc51d230f2c6ea2d54088c164" },
        "permissions.contents" = { owned = "6f3658822a73dc4c1d09ba64a062d0d1ef89fb250f5f5923c3a1755c2f63b1db" },
      },
      containers = [
        "concurrency",
        "jobs",
        "jobs.gate",
        "permissions",
      ],
      comments = {
        "jobs.gate.steps" = [
          {
            within = [
              0,
              "uses",
            ],
            slot = "trailing",
            text = "v7.0.1",
          },
          {
            within = [
              1,
              "uses",
            ],
            slot = "trailing",
            text = "v5.4.0",
          },
        ],
      },
    },
    origins = {
      "concurrency.cancel-in-progress" = "github-actions/github-actions.outputs.\".github/workflows/ci.yml\".concurrency.cancel-in-progress",
      "concurrency.group" = "github-actions/github-actions.outputs.\".github/workflows/ci.yml\".concurrency.group",
      "jobs.gate.runs-on" = "github-actions/github-actions.outputs.\".github/workflows/ci.yml\".jobs.gate.runs-on",
      "jobs.gate.steps" = "github-actions/github-actions.outputs.\".github/workflows/ci.yml\".jobs.gate.steps",
      "jobs.gate.strategy" = "github-actions/github-actions.outputs.\".github/workflows/ci.yml\".jobs.gate.strategy",
      "jobs.gate.timeout-minutes" = "github-actions/github-actions.outputs.\".github/workflows/ci.yml\".jobs.gate.timeout-minutes",
      name = "github-actions/github-actions.outputs.\".github/workflows/ci.yml\".name",
      on = "github-actions/github-actions.outputs.\".github/workflows/ci.yml\".on",
      "permissions.contents" = "github-actions/github-actions.outputs.\".github/workflows/ci.yml\".permissions.contents",
    },
    registries = {
      github-actions = {
        registry = "loqui",
      },
    },
    sources = {
      "jobs.gate.strategy" = 'project,
      "jobs.gate.timeout-minutes" = 'project,
    },
    containers = {
      concurrency = 'Members,
      jobs = 'Members,
      "jobs.gate" = 'Members,
      permissions = 'Members,
    },
    created = true,
  },
  ".loqui/check-pins.py" = {
    registries = {
      check-pins = {
        registry = "loqui",
      },
    },
    text = {
      hash = "480a2a784bb96e065e8f2ff06a92c99bc8c84e682a6010aff4eb955d80d99433",
      origin = "check-pins/check-pins.script",
      source = 'registry,
    },
  },
  LICENSE = {
    registries = {
      license = {
        registry = "loqui",
      },
    },
    text = {
      hash = "89a80b0bbc4a5775ae915bb8966075a7b98eccf3218121df176a24c8cde345f6",
      seeded = true,
      origin = "license/license.outputs.LICENSE",
      source = 'registry,
    },
  },
  "hk.pkl" = {
    registries = {
      hk = {
        registry = "loqui",
      },
    },
    text = {
      hash = "721c2627ea03c9474aec21ce82bb5e79985b89b8a13815f7d6761b0a148eccbd",
      origin = "hk/hk.outputs.\"hk.pkl\"",
      source = 'project,
    },
  },
  "mise.toml" = {
    record = {
      scheme = 'meros-1,
      entries = {
        "hooks.postinstall" = { owned = "b6bf428965e777136c1b0aa4e4ff9d9a6c4c1b50ae743403b7ab6022f6a25249" },
        "settings.experimental" = { owned = "b5bea41b6c623f7c09f1bf24dcae58ebab3c0cdd90ad966bc43a45b44867e12b" },
        "tasks.\"loqui:gens\".description" = { owned = "7059cf147eff6945a7f409fd0a03792e95ede77113e512e09d3876ac0d6f8fbb" },
        "tasks.\"loqui:gens\".run" = { owned = "c5d4f1f34f4108d244d18595266d51354d039aeafdb028924fe9000f67065514" },
        "tasks.test.depends[=\"test:*\"]" = { owned = "7f99be9a0fcfe66dd13d5880341407a252bb8192c9b33ffc1434cec9839843c6" },
        "tasks.test.description" = { owned = "b92e650084b966e3007af37522cd4e76db61b293264ce28ddf0feeaf2911f89f" },
        "tools.hk" = { owned = "3b269e1ece970ba24802d56fa572af6ef4cd3bc14851156a20bd38ac16b527a0" },
        "tools.jactionlint" = { owned = "4da3a32e407f0547e5f68742271d356c7f9e8fd6a02e1dff1f1c58a6310690e7" },
        "tools.ruff" = { owned = "07ac521cccb8c1d2279a2b3c91a5383996a36b014e36ea2622bbafbcf741641f" },
        "tools.shellcheck" = { owned = "3b86e7201bc6023aba138a7b502b5a3d16d3bcc87fb95b1654b716a8a3ea2f6b" },
        "tools.ty" = { owned = "6cf872d1b49a1f5f32b2fb4d0ce52e3b016bc2e49cc34b53e2232faef7c5cd1a" },
        "tools.uv" = { owned = "10002d4ecb244059bd44f5116c08e13293402c4fe56f26fa07acafb0ca99df2d" },
      },
      containers = [
        "hooks",
        "settings",
        "tasks.\"loqui:gens\"",
        "tasks.test",
        "tasks.test.depends",
      ],
    },
    origins = {
      "hooks.postinstall" = "mise/mise.hooks.postinstall",
      "settings.experimental" = "mise/mise.settings.experimental",
      "tasks.\"loqui:gens\".description" = "mise/mise.tasks.\"loqui:gens\".description",
      "tasks.\"loqui:gens\".run" = "mise/mise.tasks.\"loqui:gens\".run",
      "tasks.test.depends[=\"test:*\"]" = "mise/mise.tasks.test.depends",
      "tasks.test.description" = "mise/mise.tasks.test.description",
      "tools.hk" = "mise/mise.tools.hk",
      "tools.jactionlint" = "mise/mise.tools.jactionlint",
      "tools.ruff" = "mise/mise.tools.ruff",
      "tools.shellcheck" = "mise/mise.tools.shellcheck",
      "tools.ty" = "mise/mise.tools.ty",
      "tools.uv" = "mise/mise.tools.uv",
    },
    registries = {
      mise = {
        registry = "loqui",
      },
    },
    containers = {
      hooks = 'Members,
      settings = 'Members,
      tasks = 'Members,
      "tasks.\"loqui:check\"" = 'Members,
      "tasks.\"loqui:check-pins\"" = 'Members,
      "tasks.\"loqui:ci\"" = 'Members,
      "tasks.\"loqui:fix\"" = 'Members,
      "tasks.\"loqui:gens\"" = 'Members,
      "tasks.\"loqui:update\"" = 'Members,
      "tasks.\"loqui:verify\"" = 'Members,
      "tasks.\"test:pytest\"" = 'Members,
      "tasks.test" = 'Members,
      "tasks.test.depends" = 'Set,
      tools = 'Members,
    },
  },
  "ruff.toml" = {
    record = {
      scheme = 'meros-1,
      entries = {
        "format.docstring-code-format" = { owned = "b5bea41b6c623f7c09f1bf24dcae58ebab3c0cdd90ad966bc43a45b44867e12b" },
        line-length = { owned = "ad57366865126e55649ecb23ae1d48887544976efea46a48eb5d85a6eeb4d306" },
        "lint.ignore[=\"COM812\"]" = { owned = "b015a30830ee033726de9d9da9a8bb957155fb4f64be565359f6c85f85a72e6f" },
        "lint.ignore[=\"CPY001\"]" = { owned = "5baec8ba2570f686fe9ce9839642c970c5671b9d0c0c37e37da00a41e69bc93b" },
        "lint.ignore[=\"D203\"]" = { owned = "71a99e61be837415ddc492deace8349215fd7ec70c3c9aa2ecd0a775137f8b7c" },
        "lint.ignore[=\"D213\"]" = { owned = "29c7a645fa59ff49190d6c639bd4f2d8db73a0f1d0c7b1a385b2c38bf78a3c65" },
        "lint.ignore[=\"ISC001\"]" = { owned = "211f88e6095e5f2477401864fdc9c42e6e228abcc5e3a594593de8fef3eb4a99" },
        "lint.ignore[=\"S603\"]" = { owned = "aaeb7c9275ba9e59b43e3a6d405c79403c7da85ee80eb2f1f55017af0afb251e" },
        "lint.per-file-ignores.\"*_test.py\"[=\"D\"]" = { owned = "8f097023401b3d58704c1f3abea8ec2eba57c387f09d10125cd66076afd13b1e" },
        "lint.per-file-ignores.\"*_test.py\"[=\"PLR2004\"]" = { owned = "bf44365f9ae53e582fb3dae2d919d21ab3d50484a54be1bffcdb550da8161480" },
        "lint.per-file-ignores.\"*_test.py\"[=\"S101\"]" = { owned = "cec1097810aed831e36124b362834411ba8e231cadfca87e39d2e1bff9600999" },
        "lint.per-file-ignores.\"conftest.py\"[=\"D\"]" = { owned = "8f097023401b3d58704c1f3abea8ec2eba57c387f09d10125cd66076afd13b1e" },
        "lint.per-file-ignores.\"conftest.py\"[=\"S101\"]" = { owned = "cec1097810aed831e36124b362834411ba8e231cadfca87e39d2e1bff9600999" },
        "lint.per-file-ignores.\"test_*.py\"[=\"D\"]" = { owned = "8f097023401b3d58704c1f3abea8ec2eba57c387f09d10125cd66076afd13b1e" },
        "lint.per-file-ignores.\"test_*.py\"[=\"PLR2004\"]" = { owned = "bf44365f9ae53e582fb3dae2d919d21ab3d50484a54be1bffcdb550da8161480" },
        "lint.per-file-ignores.\"test_*.py\"[=\"S101\"]" = { owned = "cec1097810aed831e36124b362834411ba8e231cadfca87e39d2e1bff9600999" },
        "lint.select[=\"ALL\"]" = { owned = "f7bf02205180c74a524975ebf196de183687fce74240334bca6655b30e226c83" },
      },
      containers = [
        "format",
        "lint",
        "lint.ignore",
        "lint.per-file-ignores",
        "lint.per-file-ignores.\"*_test.py\"",
        "lint.per-file-ignores.\"conftest.py\"",
        "lint.per-file-ignores.\"test_*.py\"",
        "lint.select",
      ],
    },
    origins = {
      "format.docstring-code-format" = "ruff/ruff.format.docstring-code-format",
      line-length = "ruff/ruff.line-length",
      "lint.ignore[=\"COM812\"]" = "ruff/ruff.lint.ignore",
      "lint.ignore[=\"CPY001\"]" = "ruff/ruff.lint.ignore",
      "lint.ignore[=\"D203\"]" = "ruff/ruff.lint.ignore",
      "lint.ignore[=\"D213\"]" = "ruff/ruff.lint.ignore",
      "lint.ignore[=\"ISC001\"]" = "ruff/ruff.lint.ignore",
      "lint.ignore[=\"S603\"]" = "ruff/ruff.lint.ignore",
      "lint.per-file-ignores.\"*_test.py\"[=\"D\"]" = "ruff/ruff.lint.per-file-ignores.\"*_test.py\"",
      "lint.per-file-ignores.\"*_test.py\"[=\"PLR2004\"]" = "ruff/ruff.lint.per-file-ignores.\"*_test.py\"",
      "lint.per-file-ignores.\"*_test.py\"[=\"S101\"]" = "ruff/ruff.lint.per-file-ignores.\"*_test.py\"",
      "lint.per-file-ignores.\"conftest.py\"[=\"D\"]" = "ruff/ruff.lint.per-file-ignores.\"conftest.py\"",
      "lint.per-file-ignores.\"conftest.py\"[=\"S101\"]" = "ruff/ruff.lint.per-file-ignores.\"conftest.py\"",
      "lint.per-file-ignores.\"test_*.py\"[=\"D\"]" = "ruff/ruff.lint.per-file-ignores.\"test_*.py\"",
      "lint.per-file-ignores.\"test_*.py\"[=\"PLR2004\"]" = "ruff/ruff.lint.per-file-ignores.\"test_*.py\"",
      "lint.per-file-ignores.\"test_*.py\"[=\"S101\"]" = "ruff/ruff.lint.per-file-ignores.\"test_*.py\"",
      "lint.select[=\"ALL\"]" = "ruff/ruff.lint.select",
    },
    registries = {
      ruff = {
        registry = "loqui",
      },
    },
    containers = {
      format = 'Members,
      lint = 'Members,
      "lint.ignore" = 'Set,
      "lint.per-file-ignores" = 'Members,
      "lint.per-file-ignores.\"*_test.py\"" = 'Set,
      "lint.per-file-ignores.\"conftest.py\"" = 'Set,
      "lint.per-file-ignores.\"test_*.py\"" = 'Set,
      "lint.select" = 'Set,
    },
  },
  "tests/scrut/fixture" = {
    registries = {
      scrut = {
        registry = "loqui",
      },
    },
    text = {
      hash = "e1e89e3b320f1c3c8b749891407394849f2b1e9f6e17ad2eac6fa81a4ce99bfa",
      origin = "scrut/scrut.outputs.\"tests/scrut/fixture\"",
      source = 'registry,
    },
  },
  "tests/scrut/fixture.md" = {
    registries = {
      scrut = {
        registry = "loqui",
      },
    },
    text = {
      hash = "539e9a2d46dcfc3c0a7b97c649c69db8aedb1b3503373f3d909f291c2f1d00fe",
      seeded = true,
      origin = "scrut/scrut.outputs.\"tests/scrut/fixture.md\"",
      source = 'registry,
    },
  },
  "ty.toml" = {
    record = {
      scheme = 'meros-1,
      entries = {
        "rules.all" = { owned = "4d01709fcd599118652e3b27bd0ca97c802f832183d01f76a034755f2bc62fa3" },
      },
    },
    origins = {
      "rules.all" = "ty/ty.rules.all",
    },
    registries = {
      ty = {
        registry = "loqui",
      },
    },
    containers = {
      rules = 'Members,
    },
  },
}
