# Written by gens sync: what it wrote into each file, and where each value came from.
{
  ".github/workflows/ci.yml" = {
    record = {
      scheme = 'meros-1,
      entries = {
        "concurrency.cancel-in-progress" = { owned = "b5bea41b6c623f7c09f1bf24dcae58ebab3c0cdd90ad966bc43a45b44867e12b" },
        "concurrency.group" = { owned = "a54c088b6b140772bcd5d81f895caaa34f82a99be678dcf350ac4fd07ff47d69" },
        "jobs.gate.env.MISE_LOCKED" = { owned = "391552c099c101b131feaf24c5795a6a15bc8ec82015424e0d2b4274a369a0bf" },
        "jobs.gate.env.MISE_LOCKED_SCOPES" = { owned = "471cacee86a419f75111098ba664eeb1e7db51b9436a9821c23851df5ed52c15" },
        "jobs.gate.runs-on" = { owned = "143aa7b7add26b5b9dac6a97b3c390d5c93105c52bf6bb961bd28bc38176114a" },
        "jobs.gate.steps" = { owned = "3256b3e47a18b2c49b758ef354f301e156d6b351f7b9baaefdcb6c4cc4e7f77f" },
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
      "jobs.gate.env.MISE_LOCKED" = "github-actions/github-actions.outputs.\".github/workflows/ci.yml\".jobs.gate.env.MISE_LOCKED",
      "jobs.gate.env.MISE_LOCKED_SCOPES" = "github-actions/github-actions.outputs.\".github/workflows/ci.yml\".jobs.gate.env.MISE_LOCKED_SCOPES",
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
      "jobs.gate.env" = 'Members,
      permissions = 'Members,
    },
    adopted = [
      "jobs.gate.env.MISE_LOCKED",
      "jobs.gate.env.MISE_LOCKED_SCOPES",
    ],
    created = true,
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
      hash = "4f7131f52d4513db604b4ed4174ebc8216896d2aaa86b37e9985fffe25c3529a",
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
        "settings.lockfile" = { owned = "b5bea41b6c623f7c09f1bf24dcae58ebab3c0cdd90ad966bc43a45b44867e12b" },
        "settings.lockfile_platforms[=\"linux-x64\"]" = { owned = "8def0d7e4a8dd04bd853afa8d981a0fad00544bc8fcf500a450912f130bab394" },
        "settings.lockfile_platforms[=\"macos-arm64\"]" = { owned = "b995fbcf0f43e0f868d64448ce086ce9b2be4840e5444a415c01ab493302c60f" },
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
        "tasks.test",
        "tasks.test.depends",
      ],
    },
    origins = {
      "hooks.postinstall" = "mise/mise.hooks.postinstall",
      "settings.experimental" = "mise/mise.settings.experimental",
      "settings.lockfile" = "mise/mise.settings.lockfile",
      "settings.lockfile_platforms[=\"linux-x64\"]" = "mise/mise.settings.lockfile_platforms",
      "settings.lockfile_platforms[=\"macos-arm64\"]" = "mise/mise.settings.lockfile_platforms",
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
      "settings.lockfile_platforms" = 'Set,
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
    adopted = [
      "settings.lockfile",
      "settings.lockfile_platforms[=\"linux-x64\"]",
      "settings.lockfile_platforms[=\"macos-arm64\"]",
    ],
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
        "lint.ignore[=\"EM\"]" = { owned = "d7ea4556609ba01acab84351d8b754a3931e96fb51330bfa9434431288022bfb" },
        "lint.ignore[=\"ISC001\"]" = { owned = "211f88e6095e5f2477401864fdc9c42e6e228abcc5e3a594593de8fef3eb4a99" },
        "lint.ignore[=\"S603\"]" = { owned = "aaeb7c9275ba9e59b43e3a6d405c79403c7da85ee80eb2f1f55017af0afb251e" },
        "lint.ignore[=\"TRY003\"]" = { owned = "f668780b3d502cf6151a30cdf720b49cc6da2061090f1987689f1d9a6f14f648" },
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
      "lint.ignore[=\"EM\"]" = "ruff/ruff.lint.ignore",
      "lint.ignore[=\"ISC001\"]" = "ruff/ruff.lint.ignore",
      "lint.ignore[=\"S603\"]" = "ruff/ruff.lint.ignore",
      "lint.ignore[=\"TRY003\"]" = "ruff/ruff.lint.ignore",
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
      "lint.flake8-type-checking" = 'Members,
      "lint.flake8-type-checking.runtime-evaluated-decorators" = 'Set,
      "lint.ignore" = 'Set,
      "lint.per-file-ignores" = 'Members,
      "lint.per-file-ignores.\"**/tests/**\"" = 'Set,
      "lint.per-file-ignores.\"*_test.py\"" = 'Set,
      "lint.per-file-ignores.\"conftest.py\"" = 'Set,
      "lint.per-file-ignores.\"test_*.py\"" = 'Set,
      "lint.pydocstyle" = 'Members,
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
      hash = "6bff452f3d67ad6b4c6b59056701f71b8f35dd660dea3f7f14d26b50cd200028",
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
      hash = "c7136cd74f133278d950940460bd69487cb8b5950c63c58724c511e45e615bb2",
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
