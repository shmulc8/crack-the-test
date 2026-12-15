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
    certificates.extend(data["beta"][key] for key in ("certificate_10x17", "certificate_10x18", "exclusion_9x16"))
    certificates.extend(item["certificate"] for item in data["coin_weighing"].values())
    paired = data["paired_rows"]
    for bound in paired["endpoints"]:
        n, q = bound["n"], bound["q"]
        folder = paired["directory"] + "/certificates"
        certificates.extend([f"{folder}/beta_Q{n}_le_{q}.txt", f"{folder}/M{n-1}_le_{q-1}.txt"])
    certificates.extend(data["finite_bounds"][k] for k in ("table", "preprint"))
    missing = [p for p in certificates if not (root / p).is_file()]
    if missing:
        raise ValueError("missing certificate file(s): " + ", ".join(missing))
    return data


def render(data):
    exact = data["beta"]["exact"]
    values = ", ".join(map(str, exact))
    lines = [
        BEGIN,
        f"As of **{data['as_of']}**. Exact β(Q_n) for n=1..{len(exact)}: "
        f"`[{values}]` (index n starts at 1).",
        "",
        "Each certificate gives an upper bound. In the quiz interpretation, a "
        "strategy uses q fixed guesses and one deduced final submission "
        "(q+1 attempts). These bounds may not be optimal.",
        "",
        "| n | bound from the cited literature | certified statement | certificate | guaranteed attempts |",
        "|---:|---|---|---|---:|",
    ]
    for bound in data["upper_bounds"]:
        lines.append(
            f"| {bound['n']} | {bound['previous_published_q']} ({bound['previous_sources']}) | "
            f"`beta(Q_{bound['n']}) <= {bound['q']}` | "
            f"[Matrix]({bound['certificate']}) | "
            f"{bound['q'] + 1} |"
        )
    m14 = data["coin_weighing"]["M(14)"]
    m23 = data["coin_weighing"]["M(23)"]
    finite = data["finite_bounds"]
    binary = data["coin_weighing"]
    paired = data["paired_rows"]
    improved = {n for row in paired["endpoints"]
                for n in range(row["baseline_max_n"] + 1, row["n"] + 1)}
    extremal = data["extremal"]
    lines += [
        "",
        f"`M(14) = {m14['value']}` is exact; its certificate is "
        f"[`{m14['certificate']}`]({m14['certificate']}).",
        "",
        f"[`M(23) <= {m23['upper_bound']}`]({m23['certificate']}) follows from a binary "
        "projection of the Q₂₄ matrix. The direct check covers all 8,388,608 subset sums.",
        "",
        "The ternary lifts also certify " + " and ".join(
            f"[`{name} <= {binary[name]['upper_bound']}`]({binary[name]['certificate']})"
            for name in ("M(21)", "M(26)")) + ".",
        "",
        f"The [sign-only paired-row construction]({paired['directory']}/) improves the shifted "
        f"Lu–Ye Table 4 comparison in **{len(improved)} dimensions** from Q{min(improved)} "
        f"through Q{max(improved)}. The [coupled sign and ternary table]({finite['table']}) "
        f"raises that count to **{finite['shifted_table4_gains']}** over the same range. See the [prior-art audit](preprint/NOVELTY.md).",
        "",
        f"The [9×16 exclusion]({data['beta']['exclusion_9x16']}) and the "
        f"[14-coin certificate]({m14['certificate']}) determine the maximum widths "
        f"of a nine-row sign matrix (**E(9) = {extremal['E(9)']}**) and an eight-row "
        f"binary matrix (**D(8) = {extremal['D(8)']}**) with distinct subset sums. "
        f"The weighing numbers [M(15)]({binary['M(15)']['certificate']}), "
        f"[M(16)]({binary['M(16)']['certificate']}) and [M(17)]({binary['M(17)']['certificate']}) are all {binary['M(17)']['value']}.",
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
