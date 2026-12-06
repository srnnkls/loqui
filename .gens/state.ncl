# Written by gens sync: what it wrote into each file, and where each value came from.
{
  ".github/workflows/ci.yml" = {
    record = {
      scheme = 'meros-1,
      entries = {
        "concurrency.cancel-in-progress" = { owned = "b5bea41b6c623f7c09f1bf24dcae58ebab3c0cdd90ad966bc43a45b44867e12b" },
        "concurrency.group" = { owned = "a54c088b6b140772bcd5d81f895caaa34f82a99be678dcf350ac4fd07ff47d69" },
        "jobs.gate.runs-on" = { owned = "143aa7b7add26b5b9dac6a97b3c390d5c93105c52bf6bb961bd28bc38176114a" },
        "jobs.gate.steps" = { owned = "f2f8b2141a810821705ddcdefab80e6899aa8d3cd58ab1565745168898f979d1" },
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
      "concurrency.cancel-in-progress" = "ci/ci.outputs.\".github/workflows/ci.yml\".concurrency.cancel-in-progress",
      "concurrency.group" = "ci/ci.outputs.\".github/workflows/ci.yml\".concurrency.group",
      "jobs.gate.runs-on" = "ci/ci.outputs.\".github/workflows/ci.yml\".jobs.gate.runs-on",
      "jobs.gate.steps" = "ci/ci.outputs.\".github/workflows/ci.yml\".jobs.gate.steps",
      "jobs.gate.strategy" = "ci/ci.outputs.\".github/workflows/ci.yml\".jobs.gate.strategy",
      "jobs.gate.timeout-minutes" = "ci/ci.outputs.\".github/workflows/ci.yml\".jobs.gate.timeout-minutes",
      name = "ci/ci.outputs.\".github/workflows/ci.yml\".name",
      on = "ci/ci.outputs.\".github/workflows/ci.yml\".on",
      "permissions.contents" = "ci/ci.outputs.\".github/workflows/ci.yml\".permissions.contents",
    },
    registries = {
      ci = {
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
      common = {
        registry = "loqui",
      },
    },
    text = {
      hash = "480a2a784bb96e065e8f2ff06a92c99bc8c84e682a6010aff4eb955d80d99433",
      origin = "common/common.check-pins",
      source = 'registry,
    },
  },
  ".loqui/hk/gate.pkl" = {
    registries = {
      common = {
        registry = "loqui",
      },
    },
    text = {
      hash = "30fd652c7ca5c9c154e89d96748cf5ee71b0220352c8854ceb58ddb203516893",
      origin = "common/common.gate",
      source = 'registry,
    },
  },
  ".loqui/hk/languages.pkl" = {
    registries = {
      hk = {
        registry = "loqui",
      },
    },
    text = {
      hash = "aa757733bf9d2f880313fc3f1ba70fe1fb4f350bdea15fb5384851e242c74f8a",
      origin = "hk/hk.outputs.\".loqui/hk/languages.pkl\"",
      source = 'registry,
    },
  },
  ".loqui/hk/python.pkl" = {
    registries = {
      python = {
        registry = "loqui",
      },
    },
    text = {
      hash = "bfe774e1b35802658fb969a2afa918a062f6dcce3554fbeebdc707e3ab733186",
      origin = "python/python.hk",
      source = 'registry,
    },
  },
  ".loqui/python/ruff.toml" = {
    registries = {
      python = {
        registry = "loqui",
      },
    },
    text = {
      hash = "ecd1ef41434d6c39d0b5c0ff1e563164548c06cb314618802c54efa4f5c6ad20",
      origin = "python/python.ruff",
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
  "mise.toml" = {
    record = {
      scheme = 'meros-1,
      entries = {
        "hooks.postinstall" = { owned = "b6bf428965e777136c1b0aa4e4ff9d9a6c4c1b50ae743403b7ab6022f6a25249" },
        "settings.experimental" = { owned = "b5bea41b6c623f7c09f1bf24dcae58ebab3c0cdd90ad966bc43a45b44867e12b" },
        "tasks.\"loqui:check\".description" = { owned = "ef57634316abf85ea4da028e0d69ff1ee56b78a812585820069828470cb1a31a" },
        "tasks.\"loqui:check\".run" = { owned = "5279561bde224d4b3842854b8e4a49397b7a18b2c5550d733ed2c75247d2d559" },
        "tasks.\"loqui:check-pins\".description" = { owned = "2363c502699f5a9b594f6160f9dcd7299f908c54a4505b5da7ff988f760ca1ef" },
        "tasks.\"loqui:check-pins\".run" = { owned = "92f6adbae22c7ffc2d985563dee97fd813d1f5a851562b48a526ee1a00503ed4" },
        "tasks.\"loqui:ci\".description" = { owned = "c3208c4d969c69684d453437beff41ab836999e67e14ec16e0ea7a39e2f4f5c1" },
        "tasks.\"loqui:ci\".run" = { owned = "ed091104adac1c0b9ecabde10c9cc9a5dc97bfec0a350150dcc33f63b6d00827" },
        "tasks.\"loqui:ci\".shell" = { owned = "f73e60a3e8b18060027c225a0c0f3c2d9939de4abe0c0405d94ac0794869cc50" },
        "tasks.\"loqui:ci\".usage" = { owned = "aab0c34262a02fed462d7339534771f5e11f599729dabb0cc54ec1277b05c223" },
        "tasks.\"loqui:fix\".description" = { owned = "22e91fa51d633448a800c0b457ab2b4fa886c65f8466ee5d8b71be64bcbe59fa" },
        "tasks.\"loqui:fix\".run" = { owned = "5284668fa597cdfaa399691423defc1bec20cdccbfbbe94cea329287a4e3f9e5" },
        "tasks.\"loqui:update\".description" = { owned = "fa78cb24be05877e83e9656d913e2e193fcc14d8ab1d521c7d314016fb9d8687" },
        "tasks.\"loqui:update\".run" = { owned = "1539729d2831ec12ec02babb61884aee6ac946d747dbf2eebe798d6eb290ce20" },
        "tasks.\"loqui:verify\".description" = { owned = "8357e207dadf8da37a05815b3ecfba0efae75afad6fdeae7aa772ecd2548116c" },
        "tasks.\"loqui:verify\".run" = { owned = "c62765df7a8c49f4725c47879ae6237fe34c95e1aa52ff0d57f89bd0f5f53614" },
        "tasks.test.depends[=\"test:*\"]" = { owned = "7f99be9a0fcfe66dd13d5880341407a252bb8192c9b33ffc1434cec9839843c6" },
        "tasks.test.description" = { owned = "b92e650084b966e3007af37522cd4e76db61b293264ce28ddf0feeaf2911f89f" },
        "tools.\"github:srnnkls/gens\"" = { owned = "676ffb921ef792ac6af7484f49fea1ac0b3cc715d9654698e5d6f9897bb5cc58" },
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
        "tasks.\"loqui:check\"",
        "tasks.\"loqui:check-pins\"",
        "tasks.\"loqui:ci\"",
        "tasks.\"loqui:fix\"",
        "tasks.\"loqui:update\"",
        "tasks.\"loqui:verify\"",
        "tasks.test",
        "tasks.test.depends",
      ],
    },
    origins = {
      "hooks.postinstall" = "common/common.mise.hooks.postinstall",
      "settings.experimental" = "common/common.mise.settings.experimental",
      "tasks.\"loqui:check\".description" = "common/common.mise.tasks.\"loqui:check\".description",
      "tasks.\"loqui:check\".run" = "common/common.mise.tasks.\"loqui:check\".run",
      "tasks.\"loqui:check-pins\".description" = "common/common.mise.tasks.\"loqui:check-pins\".description",
      "tasks.\"loqui:check-pins\".run" = "common/common.mise.tasks.\"loqui:check-pins\".run",
      "tasks.\"loqui:ci\".description" = "common/common.mise.tasks.\"loqui:ci\".description",
      "tasks.\"loqui:ci\".run" = "common/common.mise.tasks.\"loqui:ci\".run",
      "tasks.\"loqui:ci\".shell" = "common/common.mise.tasks.\"loqui:ci\".shell",
      "tasks.\"loqui:ci\".usage" = "common/common.mise.tasks.\"loqui:ci\".usage",
      "tasks.\"loqui:fix\".description" = "common/common.mise.tasks.\"loqui:fix\".description",
      "tasks.\"loqui:fix\".run" = "common/common.mise.tasks.\"loqui:fix\".run",
      "tasks.\"loqui:update\".description" = "common/common.mise.tasks.\"loqui:update\".description",
      "tasks.\"loqui:update\".run" = "common/common.mise.tasks.\"loqui:update\".run",
      "tasks.\"loqui:verify\".description" = "common/common.mise.tasks.\"loqui:verify\".description",
      "tasks.\"loqui:verify\".run" = "common/common.mise.tasks.\"loqui:verify\".run",
      "tasks.test.depends[=\"test:*\"]" = "common/common.mise.tasks.test.depends",
      "tasks.test.description" = "common/common.mise.tasks.test.description",
      "tools.\"github:srnnkls/gens\"" = "common/common.mise.tools.\"github:srnnkls/gens\"",
      "tools.hk" = "common/common.mise.tools.hk",
      "tools.jactionlint" = "common/common.mise.tools.jactionlint",
      "tools.ruff" = "python/python.tools.ruff",
      "tools.shellcheck" = "common/common.mise.tools.shellcheck",
      "tools.ty" = "python/python.tools.ty",
      "tools.uv" = "common/common.mise.tools.uv",
    },
    registries = {
      common = {
        registry = "loqui",
      },
      python = {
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
      "tasks.\"loqui:update\"" = 'Members,
      "tasks.\"loqui:verify\"" = 'Members,
      "tasks.test" = 'Members,
      "tasks.test.depends" = 'Set,
      tools = 'Members,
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
      "rules.all" = "python/python.ty.rules.all",
    },
    registries = {
      python = {
        registry = "loqui",
      },
    },
    containers = {
      rules = 'Members,
    },
  },
}
