# /// script
# requires-python = ">=3.12"
# dependencies = ["pytest>=8", "ruamel.yaml>=0.18", "tomlkit>=0.13"]
# ///
"""Tests for `bin/loqui`; run with `uv run --script tests/loqui_test.py`."""

import importlib.machinery
import importlib.util
import json
import sys
from pathlib import Path
from types import ModuleType

import pytest

LOQUI = Path(__file__).resolve().parents[1] / "bin" / "loqui"


def load_loqui() -> ModuleType:
    loader = importlib.machinery.SourceFileLoader("loqui", str(LOQUI))
    spec = importlib.util.spec_from_loader("loqui", loader)
    if spec is None:
        raise ImportError(LOQUI)
    module = importlib.util.module_from_spec(spec)
    loader.exec_module(module)
    return module


loqui = load_loqui()

GATE_STEPS = """
    steps:
      - uses: actions/checkout@v7
      - uses: jdx/mise-action@v5
      - run: mise run loqui:check
"""


def workflow(jobs: str, on: str = "[push, pull_request]") -> str:
    return f"name: ci\non: {on}\njobs:\n{jobs}"


def gate_job(header: str) -> str:
    return f"  gate:\n{header}    runs-on: ubuntu-latest\n{GATE_STEPS}"


@pytest.fixture
def project(tmp_path: Path) -> Path:
    (tmp_path / ".github" / "workflows").mkdir(parents=True)
    return tmp_path


def write(project: Path, name: str, text: str) -> None:
    (project / ".github" / "workflows" / name).write_text(text, encoding="utf-8")


def checks_of(project: Path, header: str) -> object:
    write(project, "ci.yml", workflow(gate_job(header)))
    return loqui.gate_checks(project)


def test_job_without_name_or_matrix_reports_its_key(project: Path) -> None:
    assert checks_of(project, "") == ["gate"]


def test_job_name_replaces_the_key(project: Path) -> None:
    assert checks_of(project, "    name: Gate\n") == ["Gate"]


def test_matrix_values_follow_the_key(project: Path) -> None:
    header = """\
    strategy:
      matrix:
        os: [ubuntu-latest, macos-latest]
"""
    assert checks_of(project, header) == ["gate (ubuntu-latest)", "gate (macos-latest)"]


def test_matrix_values_follow_a_literal_name(project: Path) -> None:
    header = """\
    name: Gate
    strategy:
      matrix:
        os: [ubuntu-latest]
        python: ["3.12", 3.10]
"""
    assert checks_of(project, header) == ["Gate (ubuntu-latest, 3.12)", "Gate (ubuntu-latest, 3.1)"]


def test_matrix_references_in_the_name_are_substituted(project: Path) -> None:
    header = """\
    name: gate on ${{ matrix.os }}${{matrix.os}}
    strategy:
      matrix:
        os: [linux]
"""
    assert checks_of(project, header) == ["gate on linuxlinux"]


def test_include_extends_compatible_combinations_or_adds_its_own(project: Path) -> None:
    # The example of GitHub's "Expanding or adding matrix configurations".
    header = """\
    strategy:
      matrix:
        fruit: [apple, pear]
        animal: [cat, dog]
        include:
          - color: green
          - color: pink
            animal: cat
          - fruit: apple
            shape: circle
          - fruit: banana
          - fruit: banana
            animal: cat
"""
    assert checks_of(project, header) == [
        "gate (apple, cat, pink, circle)",
        "gate (apple, dog, green, circle)",
        "gate (pear, cat, pink)",
        "gate (pear, dog, green)",
        "gate (banana)",
        "gate (banana, cat)",
    ]


def test_exclude_drops_matching_combinations(project: Path) -> None:
    header = """\
    strategy:
      matrix:
        os: [ubuntu-latest, windows-latest]
        emacs: ["29.4", "30.1"]
        exclude:
          - os: windows-latest
            emacs: "29.4"
"""
    assert checks_of(project, header) == [
        "gate (ubuntu-latest, 29.4)",
        "gate (ubuntu-latest, 30.1)",
        "gate (windows-latest, 30.1)",
    ]


def test_include_only_matrix_and_booleans(project: Path) -> None:
    header = """\
    strategy:
      matrix:
        include:
          - os: ubuntu-latest
            experimental: true
"""
    assert checks_of(project, header) == ["gate (ubuntu-latest, true)"]


def test_only_gate_jobs_count_across_workflows(project: Path) -> None:
    lint = "  lint:\n    runs-on: ubuntu-latest\n    steps:\n      - run: mise run lint\n"
    write(project, "ci.yml", workflow(gate_job("") + lint, on="pull_request"))
    write(project, "more.yaml", workflow(gate_job("    name: other\n"), on="{pull_request: {}}"))
    write(project, "release.yml", workflow(lint, on="{push: {tags: ['v*']}}"))
    assert loqui.gate_checks(project) == ["gate", "other"]


def test_no_gate_job_fails(project: Path) -> None:
    write(project, "ci.yml", workflow("  lint:\n    runs-on: x\n    steps:\n      - run: make\n"))
    with pytest.raises(loqui.NoGateJobsError, match="no job"):
        loqui.gate_checks(project)


@pytest.mark.parametrize(
    ("header", "reason"),
    [
        ("    name: gate ${{ github.ref }}\n", "has an expression"),
        (
            (
                "    name: gate ${{ matrix.os }} ${{ inputs.x }}\n"
                "    strategy:\n      matrix:\n        os: [a]\n"
            ),
            "other than matrix",
        ),
        ("    name: ${{ matrix.os }}\n    strategy:\n      matrix:\n        arch: [a]\n", "lacks"),
        ("    strategy:\n      matrix: ${{ fromJSON(needs.plan.outputs.m) }}\n", "expression"),
        ("    strategy:\n      matrix:\n        os: ${{ fromJSON(vars.OS) }}\n", "not a list"),
        ("    strategy:\n      matrix:\n        os: ['${{ vars.OS }}']\n", "expression"),
        ("    strategy:\n      matrix:\n        os: [{name: a}]\n", "not a scalar"),
        ("    strategy:\n      matrix:\n        os: []\n", "no job"),
    ],
)
def test_unresolvable_job_fails_naming_it(project: Path, header: str, reason: str) -> None:
    with pytest.raises(loqui.UnresolvableJobError, match=rf"'gate' in .*ci\.yml.*{reason}"):
        checks_of(project, header)


def test_gate_outside_pull_requests_fails(project: Path) -> None:
    write(project, "ci.yml", workflow(gate_job(""), on="push"))
    with pytest.raises(loqui.UnresolvableJobError, match="pull_request"):
        loqui.gate_checks(project)


def test_dry_run_prints_the_ruleset(project: Path, capsys: pytest.CaptureFixture[str]) -> None:
    write(project, "ci.yml", workflow(gate_job("")))
    assert loqui.protect(project, loqui.ProtectRequest(dry_run=True)) == 0
    ruleset = json.loads(capsys.readouterr().out)
    assert ruleset["name"] == "loqui gate"
    assert ruleset["conditions"]["ref_name"]["include"] == ["~DEFAULT_BRANCH"]
    assert "bypass_actors" not in ruleset
    [rule] = ruleset["rules"]
    assert rule["type"] == "required_status_checks"
    assert rule["parameters"]["required_status_checks"] == [
        {"context": "gate", "integration_id": 15368}
    ]


if __name__ == "__main__":
    sys.exit(pytest.main([__file__, "-q", "-p", "no:cacheprovider"]))
