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
        "jobs.gate.steps" = { owned = "beb3c7c423ff78f9a6fed13b9c83e391a79a1d973b8cdd6b99b3a1d9813f0552" },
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
      "concurrency.cancel-in-progress" = "github-actions/github-actions.workflow.concurrency.cancel-in-progress",
      "concurrency.group" = "github-actions/github-actions.workflow.concurrency.group",
      "jobs.gate.env.MISE_LOCKED" = "github-actions/github-actions.workflow.jobs.gate.env.MISE_LOCKED",
      "jobs.gate.env.MISE_LOCKED_SCOPES" = "github-actions/github-actions.workflow.jobs.gate.env.MISE_LOCKED_SCOPES",
      "jobs.gate.runs-on" = "github-actions/github-actions.workflow.jobs.gate.runs-on",
      "jobs.gate.steps" = "github-actions/github-actions.outputs.\".github/workflows/ci.yml\".jobs.gate.steps",
      "jobs.gate.strategy" = "github-actions/github-actions.workflow.jobs.gate.strategy",
      "jobs.gate.timeout-minutes" = "github-actions/github-actions.workflow.jobs.gate.timeout-minutes",
      name = "github-actions/github-actions.workflow.name",
      on = "github-actions/github-actions.workflow.on",
      "permissions.contents" = "github-actions/github-actions.workflow.permissions.contents",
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
    adopted = [
      "jobs.gate.env.MISE_LOCKED",
      "jobs.gate.env.MISE_LOCKED_SCOPES",
    ],
    created = true,
  },
  ".github/workflows/links.yml" = {
    record = {
      scheme = 'meros-1,
      entries = {
        "concurrency.cancel-in-progress" = { owned = "b5bea41b6c623f7c09f1bf24dcae58ebab3c0cdd90ad966bc43a45b44867e12b" },
        "concurrency.group" = { owned = "959121e7db7c692adf55e1fc9839b76ae1dcfadc72fbbd9687e90d6fc89128e1" },
        "jobs.links.env.MISE_LOCKED" = { owned = "391552c099c101b131feaf24c5795a6a15bc8ec82015424e0d2b4274a369a0bf" },
        "jobs.links.runs-on" = { owned = "a89f3a1c7e4302eb4860a8ef69b915548d36d68425a4fba174fcc2fcf1036018" },
        "jobs.links.steps" = { owned = "2729aecdb8038d57f4a6349f5733c0fcbdc1dd3291e25177014b796e5931035b" },
        "jobs.links.timeout-minutes" = { owned = "e629fa6598d732768f7c726b4b621285f9c3b85303900aa912017db7617d8bdb" },
        name = { owned = "30a74f913836b3ac83478ba4c65d7cdf92af4ae3df6711f15f0e3ac0e55f7047" },
        on = { owned = "8a80e17ec320210f0c3f986387ef9ab9e520122cd4d39514096021622614f8a0" },
        "permissions.contents" = { owned = "6f3658822a73dc4c1d09ba64a062d0d1ef89fb250f5f5923c3a1755c2f63b1db" },
      },
      comments = {
        "jobs.links.steps" = [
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
      "concurrency.cancel-in-progress" = "lychee/lychee.outputs.\".github/workflows/links.yml\".concurrency.cancel-in-progress",
      "concurrency.group" = "lychee/lychee.outputs.\".github/workflows/links.yml\".concurrency.group",
      "jobs.links.env.MISE_LOCKED" = "lychee/lychee.outputs.\".github/workflows/links.yml\".jobs.links.env.MISE_LOCKED",
      "jobs.links.runs-on" = "lychee/lychee.outputs.\".github/workflows/links.yml\".jobs.links.runs-on",
      "jobs.links.steps" = "lychee/lychee.outputs.\".github/workflows/links.yml\".jobs.links.steps",
      "jobs.links.timeout-minutes" = "lychee/lychee.outputs.\".github/workflows/links.yml\".jobs.links.timeout-minutes",
      name = "lychee/lychee.outputs.\".github/workflows/links.yml\".name",
      on = "lychee/lychee.outputs.\".github/workflows/links.yml\".on",
      "permissions.contents" = "lychee/lychee.outputs.\".github/workflows/links.yml\".permissions.contents",
    },
    registries = {
      lychee = {
        registry = "loqui",
      },
    },
    sources = {
      "concurrency.cancel-in-progress" = 'project,
      "concurrency.group" = 'project,
      "jobs.links.env.MISE_LOCKED" = 'project,
      "jobs.links.runs-on" = 'project,
      "jobs.links.steps" = 'project,
      "jobs.links.timeout-minutes" = 'project,
      name = 'project,
      on = 'project,
      "permissions.contents" = 'project,
    },
    adopted = [
      "concurrency.cancel-in-progress",
      "concurrency.group",
      "jobs.links.env.MISE_LOCKED",
      "jobs.links.runs-on",
      "jobs.links.steps",
      "jobs.links.timeout-minutes",
      "name",
      "on",
      "permissions.contents",
    ],
  },
  ".satz/lint/agents.md" = {
    registries = {
      satz = {
        registry = "loqui",
      },
    },
    text = {
      hash = "431f6f1717ab41362f5dde88d7f95a067d9ef1c8b67b8a87b406cda11c834ef2",
      origin = "satz/satz.outputs.\".satz/lint/agents.md\"",
      source = 'project,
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
  "henia.toml" = {
    record = {
      scheme = 'meros-1,
      entries = {
        "lint.disable[=\"duplicate-content\"]" = { owned = "d91c76dde25744b7338d9e5aef5466426c6c440d4437700cb9101a529927a9b6" },
        "lint.disable[=\"duplicate-heading\"]" = { owned = "279fd28c3227d8512c460128478f40f80c1743504a8d4a12487479677efbb1b1" },
      },
      comments = {
        "lint.disable[=\"duplicate-content\"]" = [
          {
            within = [],
            slot = "above",
            text = "satz holds both.",
          },
        ],
      },
    },
    origins = {
      "lint.disable[=\"duplicate-content\"]" = "henia/henia.outputs.\"henia.toml\".lint.disable",
      "lint.disable[=\"duplicate-heading\"]" = "henia/henia.outputs.\"henia.toml\".lint.disable",
    },
    registries = {
      henia = {
        registry = "loqui",
      },
    },
    sources = {
      "lint.disable[=\"duplicate-content\"]" = 'project,
      "lint.disable[=\"duplicate-heading\"]" = 'project,
    },
    adopted = [
      "lint.disable[=\"duplicate-content\"]",
      "lint.disable[=\"duplicate-heading\"]",
    ],
  },
  "hk.pkl" = {
    registries = {
      hk = {
        registry = "loqui",
      },
    },
    text = {
      hash = "d7886a1f1ce19ad650d832b2c69f176e8a0a9a44046c92da4bab69da1d324e7a",
      origin = "hk/hk.outputs.\"hk.pkl\"",
      source = 'project,
    },
  },
  "lychee.toml" = {
    record = {
      scheme = 'meros-1,
      entries = {
        "exclude[=\"^https://unix\\\\.stackexchange\\\\.com/\"]" = { owned = "ef4382d078f478047252523d5d7e51f066c991503645de732bf676c58b6cf86f" },
        "exclude[=\"^https://www\\\\.gnu\\\\.org/\"]" = { owned = "80d0516a0b8d76b2b3e23c1d93da5fa6a9b98fe8442cb8c36904b7462a5e49f6" },
        include_fragments = { owned = "8141d150693fe4a7b4065d02db0c5330db2bc3596d7bba0f6566d1963c66eb72" },
        "scheme[=\"http\"]" = { owned = "a321f717224d7f734e098a468af88534a4b8e212f49fd254a9a8475dc3b248f3" },
        "scheme[=\"https\"]" = { owned = "f7fb094b065d000dcf7c9299b1b47ce220914f77f7dc67ea57e415e49c45997f" },
        timeout = { owned = "624b60c58c9d8bfb6ff1886c2fd605d2adeb6ea4da576068201b6c6958ce93f4" },
      },
    },
    origins = {
      "exclude[=\"^https://unix\\\\.stackexchange\\\\.com/\"]" = "lychee/lychee.outputs.\"lychee.toml\".exclude",
      "exclude[=\"^https://www\\\\.gnu\\\\.org/\"]" = "lychee/lychee.outputs.\"lychee.toml\".exclude",
      include_fragments = "lychee/lychee.outputs.\"lychee.toml\".include_fragments",
      "scheme[=\"http\"]" = "lychee/lychee.outputs.\"lychee.toml\".scheme",
      "scheme[=\"https\"]" = "lychee/lychee.outputs.\"lychee.toml\".scheme",
      timeout = "lychee/lychee.outputs.\"lychee.toml\".timeout",
    },
    registries = {
      lychee = {
        registry = "loqui",
      },
    },
    sources = {
      "exclude[=\"^https://unix\\\\.stackexchange\\\\.com/\"]" = 'project,
      "exclude[=\"^https://www\\\\.gnu\\\\.org/\"]" = 'project,
      include_fragments = 'project,
      "scheme[=\"http\"]" = 'project,
      "scheme[=\"https\"]" = 'project,
      timeout = 'project,
    },
    adopted = [
      "include_fragments",
      "scheme[=\"http\"]",
      "scheme[=\"https\"]",
      "timeout",
    ],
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
        "tasks.links.description" = { owned = "6996f55020e5fd5590a1d5a2037fcdbc3a0f23bcdeb742d9f24661e0c8b45eae" },
        "tasks.links.run" = { owned = "86eb862576c1e2f2683f5ca8704b61a4561c580525c87bbe871a1780b43b99cc" },
        "tasks.test.depends[=\"test:*\"]" = { owned = "7f99be9a0fcfe66dd13d5880341407a252bb8192c9b33ffc1434cec9839843c6" },
        "tasks.test.description" = { owned = "b92e650084b966e3007af37522cd4e76db61b293264ce28ddf0feeaf2911f89f" },
        "tools.\"github:srnnkls/henia\"" = { owned = "f63712a18d0f00fca4b6476f06cee09b64ba4c3fe4001b921c64e5d8f787b40c" },
        "tools.\"github:srnnkls/satz\"" = { owned = "beb7795768ce14d3408406b11381cb9cea141cbd1f9c49b5ef99b4747fb0d5f9" },
        "tools.arbitre" = { owned = "536c8d78e8a0acbef96c0881c0b313c1dc7090176417df5982b2c7c82423ca16" },
        "tools.hk" = { owned = "3b269e1ece970ba24802d56fa572af6ef4cd3bc14851156a20bd38ac16b527a0" },
        "tools.lychee" = { owned = "af3f9fef713570ac8ef200c70a169ac79520d2df14f87930523e85d099589ca5" },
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
      "hooks.postinstall" = "hk/hk.mise.hooks.postinstall",
      "settings.experimental" = "mise/mise.settings.experimental",
      "settings.lockfile" = "mise/mise.settings.lockfile",
      "settings.lockfile_platforms[=\"linux-x64\"]" = "mise/mise.settings.lockfile_platforms",
      "settings.lockfile_platforms[=\"macos-arm64\"]" = "mise/mise.settings.lockfile_platforms",
      "tasks.links.description" = "lychee/lychee.outputs.\"mise.toml\".tasks.links.description",
      "tasks.links.run" = "lychee/lychee.outputs.\"mise.toml\".tasks.links.run",
      "tasks.test.depends[=\"test:*\"]" = "mise/mise.tasks.test.depends",
      "tasks.test.description" = "mise/mise.tasks.test.description",
      "tools.\"github:srnnkls/henia\"" = "henia/henia.outputs.\"mise.toml\".tools.\"github:srnnkls/henia\"",
      "tools.\"github:srnnkls/satz\"" = "satz/satz.outputs.\"mise.toml\".tools.\"github:srnnkls/satz\"",
      "tools.arbitre" = "mise/mise.tools.arbitre",
      "tools.hk" = "hk/hk.mise.tools.hk",
      "tools.lychee" = "lychee/lychee.outputs.\"mise.toml\".tools.lychee",
      "tools.ruff" = "mise/mise.tools.ruff",
      "tools.shellcheck" = "mise/mise.tools.shellcheck",
      "tools.ty" = "mise/mise.tools.ty",
      "tools.uv" = "mise/mise.tools.uv",
    },
    registries = {
      henia = {
        registry = "loqui",
      },
      hk = {
        registry = "loqui",
      },
      lychee = {
        registry = "loqui",
      },
      mise = {
        registry = "loqui",
      },
      satz = {
        registry = "loqui",
      },
    },
    sources = {
      "tasks.links.description" = 'project,
      "tasks.links.run" = 'project,
      "tools.\"github:srnnkls/satz\"" = 'project,
      "tools.lychee" = 'project,
    },
    adopted = [
      "settings.lockfile",
      "settings.lockfile_platforms[=\"linux-x64\"]",
      "settings.lockfile_platforms[=\"macos-arm64\"]",
      "tools.\"github:srnnkls/henia\"",
      "tools.\"github:srnnkls/satz\"",
      "tools.lychee",
    ],
  },
  "ruff.toml" = {
    record = {
      scheme = 'meros-1,
      entries = {
        "format.docstring-code-format" = { owned = "b5bea41b6c623f7c09f1bf24dcae58ebab3c0cdd90ad966bc43a45b44867e12b" },
        line-length = { owned = "ad57366865126e55649ecb23ae1d48887544976efea46a48eb5d85a6eeb4d306" },
        "lint.flake8-type-checking.runtime-evaluated-decorators[=\"dataclasses.dataclass\"]" = { owned = "abcf66ac0002d14e379c24b1953cef31afa283c44aefd9f9448e6ff0da8aab53" },
        "lint.flake8-type-checking.runtime-evaluated-decorators[=\"pydantic.dataclasses.dataclass\"]" = { owned = "29af7fe6f67ae966cb3129314239b98e4e031457f6bc5f0c74add5fcac0dcb2a" },
        "lint.ignore[=\"COM812\"]" = { owned = "b015a30830ee033726de9d9da9a8bb957155fb4f64be565359f6c85f85a72e6f" },
        "lint.ignore[=\"CPY001\"]" = { owned = "5baec8ba2570f686fe9ce9839642c970c5671b9d0c0c37e37da00a41e69bc93b" },
        "lint.ignore[=\"D1\"]" = { owned = "fa5df88acfdb856b6bf765f9286e5082c6f0256fffd49f1cf19bc053c7f22c89" },
        "lint.ignore[=\"D203\"]" = { owned = "71a99e61be837415ddc492deace8349215fd7ec70c3c9aa2ecd0a775137f8b7c" },
        "lint.ignore[=\"D213\"]" = { owned = "29c7a645fa59ff49190d6c639bd4f2d8db73a0f1d0c7b1a385b2c38bf78a3c65" },
        "lint.ignore[=\"EM\"]" = { owned = "d7ea4556609ba01acab84351d8b754a3931e96fb51330bfa9434431288022bfb" },
        "lint.ignore[=\"ISC001\"]" = { owned = "211f88e6095e5f2477401864fdc9c42e6e228abcc5e3a594593de8fef3eb4a99" },
        "lint.ignore[=\"PLR0911\"]" = { owned = "244fc69fe2369fa6a30102d3a496967b9100c05043a426f1d59d2bb55942ac36" },
        "lint.ignore[=\"S603\"]" = { owned = "aaeb7c9275ba9e59b43e3a6d405c79403c7da85ee80eb2f1f55017af0afb251e" },
        "lint.ignore[=\"S607\"]" = { owned = "53c921391c19cb84a62ec09810277b474dfbfbe53c7efa7e0a86a10016cf8281" },
        "lint.ignore[=\"TRY003\"]" = { owned = "f668780b3d502cf6151a30cdf720b49cc6da2061090f1987689f1d9a6f14f648" },
        "lint.per-file-ignores.\"**/tests/**\"[=\"ARG002\"]" = { owned = "2dccc21809c44f8008da1777567fdfe043618c25cbc2bb318363b4f1a2f2a242" },
        "lint.per-file-ignores.\"**/tests/**\"[=\"D\"]" = { owned = "8f097023401b3d58704c1f3abea8ec2eba57c387f09d10125cd66076afd13b1e" },
        "lint.per-file-ignores.\"**/tests/**\"[=\"PLR2004\"]" = { owned = "bf44365f9ae53e582fb3dae2d919d21ab3d50484a54be1bffcdb550da8161480" },
        "lint.per-file-ignores.\"**/tests/**\"[=\"S101\"]" = { owned = "cec1097810aed831e36124b362834411ba8e231cadfca87e39d2e1bff9600999" },
        "lint.per-file-ignores.\"*_test.py\"[=\"D\"]" = { owned = "8f097023401b3d58704c1f3abea8ec2eba57c387f09d10125cd66076afd13b1e" },
        "lint.per-file-ignores.\"*_test.py\"[=\"PLR2004\"]" = { owned = "bf44365f9ae53e582fb3dae2d919d21ab3d50484a54be1bffcdb550da8161480" },
        "lint.per-file-ignores.\"*_test.py\"[=\"S101\"]" = { owned = "cec1097810aed831e36124b362834411ba8e231cadfca87e39d2e1bff9600999" },
        "lint.per-file-ignores.\"conftest.py\"[=\"D\"]" = { owned = "8f097023401b3d58704c1f3abea8ec2eba57c387f09d10125cd66076afd13b1e" },
        "lint.per-file-ignores.\"conftest.py\"[=\"S101\"]" = { owned = "cec1097810aed831e36124b362834411ba8e231cadfca87e39d2e1bff9600999" },
        "lint.per-file-ignores.\"test_*.py\"[=\"D\"]" = { owned = "8f097023401b3d58704c1f3abea8ec2eba57c387f09d10125cd66076afd13b1e" },
        "lint.per-file-ignores.\"test_*.py\"[=\"PLR2004\"]" = { owned = "bf44365f9ae53e582fb3dae2d919d21ab3d50484a54be1bffcdb550da8161480" },
        "lint.per-file-ignores.\"test_*.py\"[=\"S101\"]" = { owned = "cec1097810aed831e36124b362834411ba8e231cadfca87e39d2e1bff9600999" },
        "lint.pydocstyle.convention" = { owned = "7d0eacef0de836233bf69fc88fcab76ae6d5d1b4bd19982d683eeec79da0cefa" },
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
      "lint.flake8-type-checking.runtime-evaluated-decorators[=\"dataclasses.dataclass\"]" = "ruff/ruff.lint.flake8-type-checking.runtime-evaluated-decorators",
      "lint.flake8-type-checking.runtime-evaluated-decorators[=\"pydantic.dataclasses.dataclass\"]" = "ruff/ruff.lint.flake8-type-checking.runtime-evaluated-decorators",
      "lint.ignore[=\"COM812\"]" = "ruff/ruff.lint.ignore",
      "lint.ignore[=\"CPY001\"]" = "ruff/ruff.lint.ignore",
      "lint.ignore[=\"D1\"]" = "ruff/ruff.lint.ignore",
      "lint.ignore[=\"D203\"]" = "ruff/ruff.lint.ignore",
      "lint.ignore[=\"D213\"]" = "ruff/ruff.lint.ignore",
      "lint.ignore[=\"EM\"]" = "ruff/ruff.lint.ignore",
      "lint.ignore[=\"ISC001\"]" = "ruff/ruff.lint.ignore",
      "lint.ignore[=\"PLR0911\"]" = "ruff/ruff.lint.ignore",
      "lint.ignore[=\"S603\"]" = "ruff/ruff.lint.ignore",
      "lint.ignore[=\"S607\"]" = "ruff/ruff.lint.ignore",
      "lint.ignore[=\"TRY003\"]" = "ruff/ruff.lint.ignore",
      "lint.per-file-ignores.\"**/tests/**\"[=\"ARG002\"]" = "ruff/ruff.lint.per-file-ignores.\"**/tests/**\"",
      "lint.per-file-ignores.\"**/tests/**\"[=\"D\"]" = "ruff/ruff.lint.per-file-ignores.\"**/tests/**\"",
      "lint.per-file-ignores.\"**/tests/**\"[=\"PLR2004\"]" = "ruff/ruff.lint.per-file-ignores.\"**/tests/**\"",
      "lint.per-file-ignores.\"**/tests/**\"[=\"S101\"]" = "ruff/ruff.lint.per-file-ignores.\"**/tests/**\"",
      "lint.per-file-ignores.\"*_test.py\"[=\"D\"]" = "ruff/ruff.lint.per-file-ignores.\"*_test.py\"",
      "lint.per-file-ignores.\"*_test.py\"[=\"PLR2004\"]" = "ruff/ruff.lint.per-file-ignores.\"*_test.py\"",
      "lint.per-file-ignores.\"*_test.py\"[=\"S101\"]" = "ruff/ruff.lint.per-file-ignores.\"*_test.py\"",
      "lint.per-file-ignores.\"conftest.py\"[=\"D\"]" = "ruff/ruff.lint.per-file-ignores.\"conftest.py\"",
      "lint.per-file-ignores.\"conftest.py\"[=\"S101\"]" = "ruff/ruff.lint.per-file-ignores.\"conftest.py\"",
      "lint.per-file-ignores.\"test_*.py\"[=\"D\"]" = "ruff/ruff.lint.per-file-ignores.\"test_*.py\"",
      "lint.per-file-ignores.\"test_*.py\"[=\"PLR2004\"]" = "ruff/ruff.lint.per-file-ignores.\"test_*.py\"",
      "lint.per-file-ignores.\"test_*.py\"[=\"S101\"]" = "ruff/ruff.lint.per-file-ignores.\"test_*.py\"",
      "lint.pydocstyle.convention" = "ruff/ruff.lint.pydocstyle.convention",
      "lint.select[=\"ALL\"]" = "ruff/ruff.lint.select",
    },
    registries = {
      ruff = {
        registry = "loqui",
      },
    },
    adopted = [
      "lint.flake8-type-checking.runtime-evaluated-decorators[=\"dataclasses.dataclass\"]",
      "lint.flake8-type-checking.runtime-evaluated-decorators[=\"pydantic.dataclasses.dataclass\"]",
      "lint.ignore[=\"D1\"]",
      "lint.ignore[=\"EM\"]",
      "lint.ignore[=\"PLR0911\"]",
      "lint.ignore[=\"S607\"]",
      "lint.ignore[=\"TRY003\"]",
      "lint.per-file-ignores.\"**/tests/**\"[=\"ARG002\"]",
      "lint.per-file-ignores.\"**/tests/**\"[=\"D\"]",
      "lint.per-file-ignores.\"**/tests/**\"[=\"PLR2004\"]",
      "lint.per-file-ignores.\"**/tests/**\"[=\"S101\"]",
      "lint.pydocstyle.convention",
    ],
  },
  "satz.toml" = {
    record = {
      scheme = 'meros-1,
      entries = {
        "lint.config.duplicate-content.min-words" = { owned = "ef2d127de37b942baad06145e54b0c619a1f22327b2ebbcfbec78f5564afe39d" },
        "lint.config.over-budget.max-page.\".md\"" = { owned = "284b7e6d788f363f910f7beb1910473e23ce9d6c871f1ce0f31f22a982d48ad4" },
        "lint.config.over-budget.max-page.\"README.md\"" = { owned = "e49ec846db7527df7ff483009fe61700e6435072c8c5b551ab08f0a13fc45a07" },
        "lint.config.over-budget.max-page.\"gens/common/README.md\"" = { owned = "47640e5f52b61369ed665d52e51fcd0d0577385d0d531b8eb91018ecb947df5d" },
        "lint.config.over-budget.max-page.\"guides/rust/README.md\"" = { owned = "5a0b83e19c5750eed6d8d46cb858d15c956a657093c08afa53133c0fbe5f04fb" },
        "lint.config.over-budget.max-page.\"guides/rust/domain.md\"" = { owned = "15197cf7214b58e67cae565e573ffd9aa44bcb81f8ee5d7185dfe8da0a16ef43" },
        "lint.enable[=\"bold-emphasis\"]" = { owned = "24676b782b5022a39a285ab74daf159f4eb209562d694bf8cf1e5b99eef0fe95" },
        "lint.enable[=\"bold-run-in-head\"]" = { owned = "140d584ee063871c2116eaef576448815f20dff55bbe0f4c0ea983f1928e930c" },
        "lint.enable[=\"caps-emphasis\"]" = { owned = "08377aefcf17bd20bfde07038d4c1caa82b0fcf74bac6eb2bb207a19068d6c3a" },
      },
      containers = [
        "lint.config.over-budget",
        "lint.config.over-budget.max-page",
      ],
    },
    origins = {
      "lint.config.duplicate-content.min-words" = "satz/satz.outputs.\"satz.toml\".lint.config.duplicate-content.min-words",
      "lint.config.over-budget.max-page.\".md\"" = "satz/satz.outputs.\"satz.toml\".lint.config.over-budget.max-page.\".md\"",
      "lint.config.over-budget.max-page.\"README.md\"" = "satz/satz.outputs.\"satz.toml\".lint.config.over-budget.max-page.\"README.md\"",
      "lint.config.over-budget.max-page.\"gens/common/README.md\"" = "satz/satz.outputs.\"satz.toml\".lint.config.over-budget.max-page.\"gens/common/README.md\"",
      "lint.config.over-budget.max-page.\"guides/rust/README.md\"" = "satz/satz.outputs.\"satz.toml\".lint.config.over-budget.max-page.\"guides/rust/README.md\"",
      "lint.config.over-budget.max-page.\"guides/rust/domain.md\"" = "satz/satz.outputs.\"satz.toml\".lint.config.over-budget.max-page.\"guides/rust/domain.md\"",
      "lint.enable[=\"bold-emphasis\"]" = "satz/satz.outputs.\"satz.toml\".lint.enable",
      "lint.enable[=\"bold-run-in-head\"]" = "satz/satz.outputs.\"satz.toml\".lint.enable",
      "lint.enable[=\"caps-emphasis\"]" = "satz/satz.outputs.\"satz.toml\".lint.enable",
    },
    registries = {
      satz = {
        registry = "loqui",
      },
    },
    sources = {
      "lint.config.duplicate-content.min-words" = 'project,
      "lint.config.over-budget.max-page.\".md\"" = 'project,
      "lint.config.over-budget.max-page.\"README.md\"" = 'project,
      "lint.config.over-budget.max-page.\"gens/common/README.md\"" = 'project,
      "lint.config.over-budget.max-page.\"guides/rust/README.md\"" = 'project,
      "lint.config.over-budget.max-page.\"guides/rust/domain.md\"" = 'project,
      "lint.enable[=\"bold-emphasis\"]" = 'project,
      "lint.enable[=\"bold-run-in-head\"]" = 'project,
      "lint.enable[=\"caps-emphasis\"]" = 'project,
    },
    adopted = [
      "lint.config.duplicate-content.min-words",
      "lint.enable[=\"bold-emphasis\"]",
      "lint.enable[=\"bold-run-in-head\"]",
      "lint.enable[=\"caps-emphasis\"]",
    ],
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
  },
}
