#!/usr/bin/env python3
"""Validate or update the generated current-results block in README.md."""

import argparse
import json
from pathlib import Path

BEGIN = "<!-- CURRENT_RESULTS:BEGIN -->"
END = "<!-- CURRENT_RESULTS:END -->"


def load_results(path: Path):
    with path.open(encoding="utf-8") as stream:
        data = json.load(stream)
    root = path.parent
    certificates = [b["certificate"] for b in data["upper_bounds"]]
    certificates.append(data["coin_weighing"]["M(14)"]["certificate"])
    missing = [p for p in certificates if not (root / p).is_file()]
    if missing:
        raise ValueError("missing certificate file(s): " + ", ".join(missing))
    return data


def render(data):
    exact = data["beta"]["exact"]
    values = ", ".join(map(str, exact))
    lines = [
        BEGIN,
        f"As of **{data['as_of']}**. Exact β(Q_n) for n=1..15: "
        f"`[{values}]` (index n starts at 1).",
        "",
        "The following are certificate-backed upper bounds; each gives a "
        "strategy using q fixed landmark queries and one deduced final submission "
        "(q+1 attempts). Their optimality is not established:",
        "",
        "| n | bound from the cited literature | certified statement | certificate | guaranteed attempts |",
        "|---:|---|---|---|---:|",
    ]
    for bound in data["upper_bounds"]:
        lines.append(
            f"| {bound['n']} | {bound['previous_published_q']} ({bound['previous_sources']}) | "
            f"`beta(Q_{bound['n']}) <= {bound['q']}` | "
            f"[`{bound['certificate']}`]({bound['certificate']}) | "
            f"{bound['q'] + 1} |"
        )
    m14 = data["coin_weighing"]["M(14)"]
    open_e9 = data["open"]["E(9)"]
    lines += [
        "",
        f"`M(14) = {m14['value']}` is exact; its certificate is "
        f"[`{m14['certificate']}`]({m14['certificate']}).",
        "",
        f"`E(9)` remains **{open_e9['status']}**: {open_e9['question']}.",
        END,
    ]
    return "\n".join(lines) + "\n"


def update_readme(readme: Path, block: str, write: bool):
    text = readme.read_text(encoding="utf-8")
    begin_count = text.count(BEGIN)
    end_count = text.count(END)
    if begin_count > 1 or end_count > 1 or (begin_count != end_count):
        raise ValueError("README must contain exactly one complete current-results marker pair")
    start = text.find(BEGIN)
    finish = text.find(END)
    if start >= 0 and finish < start:
        raise ValueError("README current-results markers are reversed")
    if start < 0 and finish < 0:
        if not write:
            raise ValueError("README is missing the current-results marker pair")
    elif start < 0 or finish < 0:
        raise ValueError("README must contain exactly one complete current-results marker pair")
    if start >= 0:
        finish += len(END)
        replacement = block.rstrip("\n")
        updated = text[:start] + replacement + text[finish:]
    elif write:
        first_heading_end = text.find("\n", text.find("#"))
        insert_at = len(text) if first_heading_end < 0 else first_heading_end + 1
        updated = text[:insert_at] + "\n" + block + "\n" + text[insert_at:]
    else:
        raise ValueError("README is missing the current-results marker pair")
    if write:
        readme.write_text(updated, encoding="utf-8")
    elif updated != text:
        raise ValueError("README current-results block is out of date")


def main():
    parser = argparse.ArgumentParser()
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--write", action="store_true", help="update only the marked README block")
    mode.add_argument("--check", action="store_true", help="check the marked README block (default)")
    parser.add_argument("--readme", type=Path, default=Path(__file__).with_name("README.md"))
    parser.add_argument("--results", type=Path, default=Path(__file__).with_name("results.json"))
    args = parser.parse_args()
    try:
        block = render(load_results(args.results))
        update_readme(args.readme, block, args.write)
    except ValueError as exc:
        parser.error(str(exc))
    print("current-results block is up to date")


if __name__ == "__main__":
    main()
