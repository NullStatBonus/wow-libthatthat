"""Generate the option checker's names and the editor annotations from the API reference.

The reference in skills/ltt-addon-quickstart/references/api is the only source. Run
`python3 tools/api.py` after changing it. tests/test_api.py fails when the files drift.
"""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tests"))
from test_contract import OPTIONS, exports, sections

CHECKER = ROOT / "samples/starter/ltt_options.lua"
TYPES = ROOT / "samples/starter/LibThatThat.types.lua"
OPTION_ARGS = OPTIONS - {"o"}
# These accept every option of another constructor. Their reference says so in prose.
ALSO = {"NewControl": ["NewFieldRow"], "NewFeaturePage": ["NewAbout"],
        "NewCollectionPage": ["NewCollectionBrowser"]}
# Rows in these lists take the options of another constructor.
ROWS = {("NewForm", "items"): ["NewFieldRow"], ("NewFormPage", "items"): ["NewForm.items", "NewFieldRow"]}
# Only check nested tables that LTT owns. Other tables can carry the addon's own fields.
NESTED = {"actions", "formLayout", "items", "pages", "recovery", "settings", "tabs"}
BASIC = {"string", "number", "boolean", "table", "function", "nil"}
VALUES = BASIC | {"true", "false"}
WORD = r"[A-Za-z]\w*"


def bullets(body):
    """Split a section into its top-level bullets: label, text."""
    for part in re.split(r"(?m)^- (?=\*\*)", body)[1:]:
        label, _, rest = part[2:].partition("**")
        yield label, rest.split("\n---")[0]


def pick(body, word):
    return "\n".join(rest for label, rest in bullets(body) if word in label.lower())


def spans(text):
    return re.findall(r"`([^`]+)`", text)


def split(text):
    """Split on commas that are not inside brackets or quotes."""
    parts, depth, part, quoted = [], 0, "", False
    for char in text:
        quoted ^= char == '"'
        if not quoted:
            depth += (char in "({[") - (char in ")}]")
            if char == "," and depth == 0:
                parts.append(part)
                part = ""
                continue
        part += char
    return [p.strip() for p in [*parts, part] if p.strip()]


def fields(text):
    """List each option as name: details. The details may hold nested parentheses."""
    found = {}
    for match in re.finditer(r"`([a-z]\w*)`", text):
        rest = text[match.end():]
        if not rest.startswith(" ("):
            if match[1] not in VALUES:
                found.setdefault(match[1], "")
            continue
        depth, end = 1, 2
        while depth and end < len(rest):
            depth += (rest[end] == "(") - (rest[end] == ")")
            end += 1
        found[match[1]] = rest[2:end - 1]
    return found


def outer(text, stop=""):
    """Drop parenthesized prose, and optionally stop at a character outside it."""
    out, depth, code = "", 0, False
    for char in text:
        code ^= char == "`"
        depth += char == "(" and not code
        if depth == 0:
            if stop and char == stop and not code:
                break
            out += char
        depth -= char == ")" and depth > 0 and not code
    return out


def entries(text, args):
    """List each option as name: details, whole line. A line names its options before its colon."""
    found, items, parent = {}, [], ""
    for indent, item in re.findall(r"(?ms)^( +)- (.*?)(?=^ +- |\Z)", text):
        # Lines below an option describe it. Lines below the options argument are the options.
        if len(indent) > 2 and parent not in OPTION_ARGS.intersection(args):
            items[-1] += item
            continue
        items.append(item)
        if len(indent) == 2:
            parent = item[1:].partition("`")[0]
    for item in items:
        names = set(spans(outer(item, ":" if item.startswith("`") else "")))
        for name, details in fields(item).items():
            if name in names:
                found[name] = (details, item)
    return found


def shape(text):
    """List the field names of documented {a, b?, c = {...}} tables. Skip tables that callbacks return."""
    found = set()
    for code in spans(re.sub(r"returns `\{[^`]*`", "", text)):
        inner = re.match(r"\{+(.*?)\}+(?:\[\])?$", code)
        for part in split(inner[1]) if inner else []:
            name = re.match(WORD, part)
            if name:
                found.add(name[0])
    return found


def lua_type(details):
    """Read the leading backticked types, such as `string` | `number`."""
    found = []
    for part in spans(re.match(r"(?:`[^`]+`(?: \| )?)*", details)[0]):
        if part.removesuffix("[]") in BASIC or re.fullmatch(r'"[^"]*"', part):
            found.append(part)
        elif part.startswith("function("):
            args = [a.strip(" ?.") for a in split(part[9:part.rindex(")")])]
            plain = all(re.fullmatch(WORD, a) for a in args)
            found.append("(fun(" + ", ".join(f"{a}: any" for a in args) + "): any)" if plain else "function")
        elif part in ("true", "false"):
            found.append("boolean")
        elif part.startswith("{"):
            found.append("table")
    return "|".join(dict.fromkeys(found)) or "any"


def line(details):
    return re.sub(r"\s+", " ", details.replace("`", "")).strip()


class Reference:
    def __init__(self):
        self.source, self.pages = exports(), sections()

    def entries(self, name):
        body = self.pages[name][1]
        return entries(pick(body, "options") or pick(body, "arguments"), self.source[name][0])

    def strings(self, name):
        """List the labels that go into a strings argument beside options, and its place."""
        args, read, _, _ = self.source[name]
        if not {"options", "strings"} <= set(args):
            return None
        _, item = self.entries(name)["strings"]
        return args.index("strings") + 1, sorted(set(read).intersection(spans(item)))

    def options(self, name):
        """List what the constructor reads. Request fields and return values are separate."""
        args, read, _, _ = self.source[name]
        labels = set((self.strings(name) or (0, []))[1])
        found = {k: v for k, (v, _) in self.entries(name).items() if k not in args and k not in labels}
        for key in set(read) - labels:
            found.setdefault(key, "")
        for each in ALSO.get(name, []):
            for key, details in self.options(each).items():
                found.setdefault(key, details.replace("required", "sometimes required"))
        return dict(sorted(found.items()))

    def nested(self, name):
        """Map each nested table that LTT reads to its field names."""
        found = {}
        for key, (_, item) in self.entries(name).items():
            if key in NESTED:
                # A page or item list also names its fields in prose, as `name` or `name()`.
                prose = re.findall(r"`([a-z]\w*)(?:\([^`]*\))?`", outer(item.partition(":")[2]))
                listed = key in ("items", "pages")
                # The tables in their parentheses belong to one of the fields, such as a page's cards.
                names = shape(outer(item)) | set(prose) - {key} if listed else shape(item)
                # A row of action buttons holds its own list.
                buttons = re.search(r"actions = \{\{(.*?)\}\}", item)
                if buttons:
                    found["buttons"] = sorted(re.findall(WORD, buttons[1]))
                for each in ROWS.get((name, key), []):
                    other, _, inner = each.partition(".")
                    names |= set(self.nested(other)[inner]) if inner else set(self.options(other))
                if names - VALUES:
                    found[key] = sorted(names - VALUES)
        return found

    def checked(self):
        for name, (args, _, _, _) in sorted(self.source.items()):
            # Beside options, a host or source is a frame.
            wanted = {"options"} if "options" in args else OPTION_ARGS
            at = next((i for i, a in enumerate(args, 1) if a in wanted), None)
            if at:
                yield name, at

    def members(self, name):
        """List controller fields and methods from the Returns bullet."""
        text = pick(self.pages[name][1], "returns")
        found = {}
        # A table that opens the bullet is the controller. Later prose explains its values.
        first = spans(text)[:1]
        if first and first[0].startswith("{"):
            listed = re.findall(r"(?m)^\s+- (?:Methods|Entry kinds|Fields)\b.*$", text)
            text = f"`{first[0]}` " + " ".join(listed)
        else:
            # Each bullet can open with one method. The rest of the bullet explains it.
            text = " ".join(re.findall(r"(?m)^\s+- (`\w+\([^`]*\)`)", text)) or text
        for code in spans(outer(text)):
            for part in split(code[1:-1]) if code.startswith("{") else [code]:
                match = re.match(r"(" + WORD + r")(\(.*\))?\??$", part)
                # A capitalized name without a call is a widget type, not a member.
                kind = match and match[1][0].isupper() and not match[2]
                if match and not kind and match[1] not in VALUES | {"view"} | set(self.source):
                    found[match[1]] = found.get(match[1]) or bool(match[2])
        return dict(sorted(found.items()))


def checker(ref):
    rows = []
    for name, at in ref.checked():
        nested = "".join(f'{key}="{" ".join(names)}",' for key, names in ref.nested(name).items())
        labels = ref.strings(name)
        strings = f'strings={{at={labels[0]},names="{" ".join(labels[1])}"}},' if labels else ""
        rows.append(f'    {name}={{at={at},names="{" ".join(ref.options(name))}",{strings}nested={{{nested}}}}},')
    return "\n".join(["local known={", *rows, "}"])


def types(ref):
    out = ["---@meta", "-- Editor annotations for LibThatThat-1.0. Generated by tools/api.py. Do not load or ship this file.", ""]
    checked = dict(ref.checked())
    for name in checked:
        out.append(f"---@class LibThatThat.{name}.Options")
        for key, details in ref.options(name).items():
            needed = re.search(r"\brequired\b(?! (?:when|for|on|with|if|unless))", details) and "sometimes" not in details
            out.append(f"---@field {key}{'' if needed else '?'} {lua_type(details)} {line(details)}".rstrip())
        out.append("")
    lib = []
    for name, (args, _, _, _) in sorted(ref.source.items()):
        body = ref.pages[name][1]
        summary = next((l for l in body.splitlines() if l and l[0] not in "*-|`"), "")
        controller = any("returns" in label.lower() and "controller" in label for label, _ in bullets(body))
        members = ref.members(name) if controller else {}
        if members:
            out.append(f"---@class LibThatThat.{name}.Controller")
            out.append("---@field [string] any")
            out += [f"---@field {m} {'function' if call else 'any'}" for m, call in members.items()]
            out.append("")
        lib.append(f"---{line(summary)}")
        for i, arg in enumerate(args, 1):
            kind = f"LibThatThat.{name}.Options" if checked.get(name) == i else "any"
            lib.append("---@param ... any" if arg == "..." else f"---@param {arg}{'?' if i > 1 else ''} {kind}")
        lib += ([f"---@return LibThatThat.{name}.Controller? controller", "---@return string? reason"]
                if members else ["---@return any ..."])
        lib += [f"function LibThatThat.{name}({', '.join(args)}) end", ""]
    return "\n".join([*out, "---@class LibThatThat", "local LibThatThat={}", "", *lib])


def build():
    ref, now = Reference(), CHECKER.read_text()
    block = r"(?s)(-- Generated by tools/api\.py\.\n).*?(\n-- End of generated names\.)"
    if not re.search(block, now):
        raise ValueError(f"No generated block in {CHECKER}")
    return {CHECKER: re.sub(block, lambda m: m[1] + checker(ref) + m[2], now), TYPES: types(ref)}


if __name__ == "__main__":
    for path, data in build().items():
        path.write_text(data)
        print(path.relative_to(ROOT))
