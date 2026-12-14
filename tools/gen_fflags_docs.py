"""Refresh the flag table in docs/fflags.html from the Rust registry."""

import argparse
from html import escape
from pathlib import Path
import re


ROOT = Path(__file__).resolve().parents[1]
REGISTRY = ROOT / "crates/luau-common/src/fflags.rs"
PAGE = ROOT / "docs/fflags.html"
START = "<!-- BEGIN GENERATED FLAGS -->\n"
END = "<!-- END GENERATED FLAGS -->"
ENTRY = re.compile(
    r'\s*(\w+):\s+\w+\s*/\s*(Bool|Int|Float|Text)\s*=\s*\w+::new\((.*)\),\s*'
    r'(Feature|Tuning|Debug),\s*"([^"]*)",\s*"([^"\\]*)";'
)
ALIAS_MODES = {
    "Present": "when set",
    "Nonzero": "enabled unless set to 0",
    "One": "enabled when set to 1",
    "Zero": "enabled when set to 0",
}
OBSERVABLE_EFFECTS = {
    "GC_GOAL": "Yes (GC timing and heap usage)",
    "GC_STEP_SIZE": "Yes (GC timing and heap usage)",
    "LuaursGenerationalGC": "Yes (GC timing and heap usage)",
    "INLINE_THRESHOLD": "Yes (bytecode and call frames)",
    "INLINE_THRESHOLD_MAX_BOOST": "Yes (bytecode and call frames)",
    "INLINE_DEPTH": "Yes (bytecode and call frames)",
    "TYPEINFO_DISABLED": "Yes (bytecode metadata)",
}


def code(value):
    return f"<code>{escape(value)}</code>"


def render_rows(source):
    constants = dict(re.findall(r"^pub const (\w+): \w+ = ([\d_]+);$", source, re.M))
    registry = re.search(r"^registry! \{\n(.*?)^}", source, re.M | re.S)[1]
    rows = []
    end = 0
    while registry[end:].strip():
        entry = ENTRY.match(registry, end)
        if entry is None:
            raise ValueError(f"Unrecognized registry entry near {registry[end:end+120]!r}")
        name, kind, args, flag_class, alias, description = entry.groups()
        end = entry.end()
        default, _, remaining = args.partition(",")
        default = default.removesuffix(" as u64")
        default = constants.get(default, default)
        if kind == "Text":
            default = "unset"
        elif not re.fullmatch(r"true|false|usize::MAX|[0-9_]+(?:\.\d+)?", default):
            raise ValueError(f"{name} has an unsupported default {default!r}")
        alias_html = code(alias) if alias else "—"
        if alias and kind == "Bool":
            mode = remaining.strip().removeprefix("EnvBool::")
            alias_html += f" ({ALIAS_MODES[mode]})"
        effect = OBSERVABLE_EFFECTS.get(name, "Yes" if flag_class == "Feature" else "No")
        rows.append(
            f'<tr id="{name.lower()}"><th scope="row">{code(name)}</th>'
            f"<td>{kind.lower()}</td><td>{code(default)}</td><td>{flag_class.lower()}</td>"
            f"<td>{effect}</td><td>{alias_html}</td><td>{escape(description)}</td></tr>"
        )
    return "\n".join(rows) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="fail if the table needs refreshing")
    args = parser.parse_args()
    original = PAGE.read_text(encoding="utf-8")
    before, table = original.split(START)
    _, after = table.split(END)
    updated = before + START + render_rows(REGISTRY.read_text(encoding="utf-8")) + END + after
    if args.check:
        if updated != original:
            parser.exit(1, "FFlags table is stale. Run python tools/gen_fflags_docs.py.\n")
    else:
        PAGE.write_text(updated, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
