# Written by gens sync: what it wrote into each file, and where each value came from.
{
  ".config/mise/conf.d/loqui-python.toml" = {
    record = {
      scheme = 'meros-1,
      entries = {
        "tools.ruff" = { owned = "07ac521cccb8c1d2279a2b3c91a5383996a36b014e36ea2622bbafbcf741641f" },
        "tools.ty" = { owned = "6cf872d1b49a1f5f32b2fb4d0ce52e3b016bc2e49cc34b53e2232faef7c5cd1a" },
        "tools.uv" = { owned = "10002d4ecb244059bd44f5116c08e13293402c4fe56f26fa07acafb0ca99df2d" },
      },
    },
    origins = {
      "tools.ruff" = "python/python.tools.ruff",
      "tools.ty" = "python/python.tools.ty",
      "tools.uv" = "python/python.tools.uv",
    },
    registries = {
      python = {
        registry = "loqui",
      },
    },
    containers = {
      tools = 'Members,
    },
  },
  ".config/mise/conf.d/loqui.toml" = {
    registries = {
      common = {
        registry = "loqui",
      },
    },
    text = {
      hash = "a0fdc7e20d7e4c6fe289bb911c2ebfb8d177e5457e712a8476a2a86e4e9248c8",
      origin = "common/common.mise",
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
      hash = "c9f19c1e0e60a1b88be4986002d463b74d854f3312ecd523c8f67bad1b3fbff4",
      origin = "common/common.gate",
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
