---
paths: "**/*.py, **/pyproject.toml"
---

# Python Modules

Package structure, imports, public APIs, and module organization.

## Core Commands

### ALWAYS Use src Layout

**NEVER use flat layout. ALWAYS use src layout.**

```
# ✓ CORRECT: src layout
project-root/
├── src/
│   └── myproject/
│       ├── __init__.py
│       ├── chat/
│       ├── storage/
│       └── llm/
├── tests/
└── pyproject.toml

# ✘ WRONG: Flat layout (tests can import from source tree)
project-root/
├── myproject/
│   ├── chat/
│   └── storage/
└── tests/
```

**Why src layout:**
- Ensures tests run against installed package, not source directory
- Prevents accidentally importing from local directory
- Catches packaging issues early

### Feature-Based Organization (NOT Layer-Based)

**Organize by domain feature, NOT by technical layer.**

```python
# ✓ CORRECT: Feature-based
src/myproject/
├── chat/
│   ├── __init__.py
│   ├── messages.py          # Message types
│   ├── session.py           # Session coordination
│   ├── formatting.py        # Message formatting
│   └── validation.py        # Message validation
├── storage/
│   ├── __init__.py
│   ├── backends.py          # Storage implementations
│   └── serialization.py
└── llm/
    ├── __init__.py
    ├── providers.py
    └── parsing.py

# ✘ WRONG: Layer-based organization
src/myproject/
├── models/                  # All dataclasses mixed
│   ├── message.py
│   ├── session.py
│   ├── storage.py
├── services/                # All business logic mixed
│   ├── chat_service.py
│   ├── storage_service.py
└── utils/                   # Grab bag
    ├── formatting.py
    └── validation.py
```

### Module Cohesion

**Keep related types and functions together. Split at ~500 lines.**

```python
# ✓ CORRECT: Cohesive module
# src/myproject/chat/messages.py
@dataclass(frozen=True, kw_only=True)
class UserMessage: ...


@dataclass(frozen=True, kw_only=True)
class AssistantMessage: ...


Message = UserMessage | AssistantMessage | SystemMessage


def format_message(message: Message) -> str: ...
def validate_message(message: Message) -> None: ...
```

**When to split modules:**
- Module exceeds ~500 lines
- Distinct concerns within module
- Natural separation emerges

**DON'T split prematurely (< 100 lines per file is too fragmented).**

### Explicit Public APIs

**ALWAYS use `__all__` in `__init__.py` to define public API.**

```python
# ✓ CORRECT: Explicit public API
# src/myproject/chat/__init__.py
from myproject.chat.messages import AssistantMessage, Message, UserMessage
from myproject.chat.session import Session

__all__ = [
    "Session",
    "Message",
    "UserMessage",
    "AssistantMessage",
]

# Usage: clean imports
from myproject.chat import Session, UserMessage

# ✘ WRONG: No __init__.py, forcing deep imports
from myproject.chat.session import Session
from myproject.chat.messages import UserMessage

# ✘ WRONG: Star imports without __all__
from myproject.chat.messages import *  # What did I just import?
```

### Dependencies Flow Inward Within a Feature

**A feature's core has no project dependencies. Coordination inside the feature depends on the core. Adapters outside it depend on the feature.**

```python
# ✓ CORRECT: Dependencies point toward the feature's core
# src/myproject/chat/messages.py
@dataclass(frozen=True, kw_only=True)
class Message: ...  # No project imports


# src/myproject/chat/session.py
from collections.abc import Callable

from myproject.chat.messages import Message


class Session:
    def __init__(self, *, store: Callable[[Message], None]) -> None: ...
    def send(self, message: Message) -> None: ...  # Depends on the core


# src/myproject/storage/backends.py
from myproject.chat import Message


def save(message: Message) -> None: ...  # Adapter depends on chat


# src/myproject/cli.py
from myproject.chat import Session
from myproject.storage.backends import save

session = Session(store=save)  # The entry point wires adapter to feature


# ✘ WRONG: The core imports its adapter
# src/myproject/chat/messages.py
from myproject.storage.backends import save  # storage already imports chat: a cycle
```

### Module-Level Constants

**Constants at module level. Separate configuration if needed.**

```python
# ✓ CORRECT: Module-level constants
# src/myproject/llm/constants.py
DEFAULT_MODEL = "gpt-4"
DEFAULT_TEMPERATURE = 0.0
MAX_RETRIES = 3
TIMEOUT_SECONDS = 30


# ✘ WRONG: Constants in unnecessary class
class LLMConfig:  # Unnecessary wrapper
    DEFAULT_MODEL = "gpt-4"
    DEFAULT_TEMPERATURE = 0.0
```

---

## Summary

- **DO** ALWAYS use src layout (`src/myproject/`)
- **DO** organize by feature/domain, NOT layer
- **DO** keep related types + functions together
- **DO** split modules at ~500 lines or when distinct concerns emerge
- **DO** use explicit `__all__` in `__init__.py`
- **DO** point dependencies toward each feature's core; adapters depend on features
- **DO** use module-level constants (NOT classes-as-namespaces)
- **DON'T** use flat layout (`myproject/` at root)
- **DON'T** organize by technical layer (models/, services/, utils/)
- **DON'T** split prematurely (< 100 lines per file)
- **DON'T** use star imports without `__all__`
- **NEVER** create circular dependencies

---

## Related
- **python-composition**: Classes vs modules (use modules for namespacing)
- **python-quality**: When to split files (section dividers = time to split)

## Supporting Documentation
- `examples.md`: Package structures, public API patterns, dependency flows
