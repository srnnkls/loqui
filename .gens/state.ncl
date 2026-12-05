# Written by gens sync: what it wrote into each file, and where each value came from.
{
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
      hash = "bdae1d88c91d109db69c11103787bd9292ee56e62c081d1012d5afda8a1124bf",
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
      hash = "6a8fbec3e7cbde4f1c44e4f850ade98faa37d76d40bc244ebfee0283f875c7ab",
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
        "tasks.\"loqui:fix\".description" = { owned = "22e91fa51d633448a800c0b457ab2b4fa886c65f8466ee5d8b71be64bcbe59fa" },
        "tasks.\"loqui:fix\".run" = { owned = "5284668fa597cdfaa399691423defc1bec20cdccbfbbe94cea329287a4e3f9e5" },
        "tasks.\"loqui:update\".description" = { owned = "fa78cb24be05877e83e9656d913e2e193fcc14d8ab1d521c7d314016fb9d8687" },
        "tasks.\"loqui:update\".run[=\"gens update .\"]" = { owned = "0b0fb3058d05c7c2e8d3a5e7c4704f687cb8f8ce7ad9c6ef52217bae49c9513f" },
        "tasks.\"loqui:update\".run[=\"hk check --all\"]" = { owned = "5279561bde224d4b3842854b8e4a49397b7a18b2c5550d733ed2c75247d2d559" },
        "tasks.\"loqui:verify\".description" = { owned = "8357e207dadf8da37a05815b3ecfba0efae75afad6fdeae7aa772ecd2548116c" },
        "tasks.\"loqui:verify\".run" = { owned = "1799836f4adbfb6be98928627da2b32a4044bde375690e2609e262da25d13aef" },
        "tools.\"cargo:https://github.com/srnnkls/gens\"" = { owned = "d263771ac61191245072ec8d8d8eb532120c8ac5d62ef3e0bf56c453e7b316ec" },
        "tools.hk" = { owned = "3b269e1ece970ba24802d56fa572af6ef4cd3bc14851156a20bd38ac16b527a0" },
        "tools.jactionlint" = { owned = "b9ee16917afb7bb24688826eabed6df6bcb6974115222eb318e4d565cfaa291e" },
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
        "tasks.\"loqui:fix\"",
        "tasks.\"loqui:update\"",
        "tasks.\"loqui:update\".run",
        "tasks.\"loqui:verify\"",
      ],
    },
    origins = {
      "hooks.postinstall" = "common/common.mise.hooks.postinstall",
      "settings.experimental" = "common/common.mise.settings.experimental",
      "tasks.\"loqui:check\".description" = "common/common.mise.tasks.\"loqui:check\".description",
      "tasks.\"loqui:check\".run" = "common/common.mise.tasks.\"loqui:check\".run",
      "tasks.\"loqui:check-pins\".description" = "common/common.mise.tasks.\"loqui:check-pins\".description",
      "tasks.\"loqui:check-pins\".run" = "common/common.mise.tasks.\"loqui:check-pins\".run",
      "tasks.\"loqui:fix\".description" = "common/common.mise.tasks.\"loqui:fix\".description",
      "tasks.\"loqui:fix\".run" = "common/common.mise.tasks.\"loqui:fix\".run",
      "tasks.\"loqui:update\".description" = "common/common.mise.tasks.\"loqui:update\".description",
      "tasks.\"loqui:update\".run[=\"gens update .\"]" = "common/common.mise.tasks.\"loqui:update\".run",
      "tasks.\"loqui:update\".run[=\"hk check --all\"]" = "common/common.mise.tasks.\"loqui:update\".run",
      "tasks.\"loqui:verify\".description" = "common/common.mise.tasks.\"loqui:verify\".description",
      "tasks.\"loqui:verify\".run" = "common/common.mise.tasks.\"loqui:verify\".run",
      "tools.\"cargo:https://github.com/srnnkls/gens\"" = "common/common.mise.tools.\"cargo:https://github.com/srnnkls/gens\"",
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
      "tasks.\"loqui:fix\"" = 'Members,
      "tasks.\"loqui:update\"" = 'Members,
      "tasks.\"loqui:update\".run" = 'Set,
      "tasks.\"loqui:verify\"" = 'Members,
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
