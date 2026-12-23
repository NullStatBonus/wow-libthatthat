"""A style reaches every role it promises, under the name and default of the design contract."""
import json
import re
import unittest

from test_contract import ROOT, SOURCE

ROLES = {r["role"]: r for r in json.loads((ROOT / "docs/design-contract.json").read_text())["roles"]}
# A style cannot set these: chat text has no frame, and Blizzard draws its own templates.
FIXED = {"chat.header.text"} | {name for name, role in ROLES.items() if role["group"] == "native"}
CALL = re.compile(r'skin\.(tone|hex|mark|media|face)\(')


def arguments(source, start):
    """Split the arguments of the call that opens before start."""
    depth, parts, part, quote = 1, [], "", ""
    for char in source[start:]:
        if quote:
            quote = "" if char == quote else quote
        elif char == '"':
            quote = char
        elif char in "([{":
            depth += 1
        elif char in ")]}":
            depth -= 1
            if not depth:
                return parts + [part.strip()]
        if char == "," and depth == 1 and not quote:
            parts.append(part.strip())
            part = ""
        else:
            part += char
    raise ValueError("Unclosed call")


def sites():
    for match in CALL.finditer(SOURCE):
        if SOURCE[:match.start()].endswith("function "):
            continue
        yield match[1], arguments(SOURCE, match.end())


class StyleRoles(unittest.TestCase):
    def test_sites_match_the_contract(self):
        wrong = []
        for kind, args in sites():
            if kind == "face" or not re.fullmatch(r'"[\w.-]+"', args[2] if len(args) > 2 else ""):
                continue
            role = ROLES.get(args[2].strip('"'))
            if not role:
                wrong.append(f"unknown role {args[2]}")
                continue
            # nil means that only the role itself, never its group, changes this paint.
            if args[1].startswith('"') and args[1].strip('"') != role["group"]:
                wrong.append(f"{role['role']}: group {args[1]}, contract {role['group']}")
            values = args[3:]
            if kind in ("tone", "mark") and all(re.fullmatch(r"\d*\.?\d+", v) for v in values):
                if " ".join(f"{float(v):g}" for v in values) != role["value"]:
                    wrong.append(f"{role['role']}: draws {values}, contract {role['value']}")
        self.assertEqual(wrong, [])

    def test_every_role_is_reachable(self):
        named = set(re.findall(r'"([\w.-]+\.[\w.-]+)"', SOURCE))
        prefixes = [p for p in re.findall(r'"([\w.-]+\.)"\s*\.\.', SOURCE) if p != "command."]
        # skin.command builds its role names from a button style and a part.
        body = SOURCE.split("function skin.command(", 1)[1].split("\nend\n", 1)[0]
        parts = set(re.findall(r'role\("(\w+)"\)', body))
        self.assertEqual(parts, {r.split(".")[2] for r, row in ROLES.items() if row["group"] == "command"
                                 and r.split(".")[1] in ("standard", "prominent", "subtle", "secondary", "disabled")})
        named |= {f"command.{key}.{part}" for part in parts for key in
                  ("standard", "prominent", "subtle", "secondary", "disabled")}
        missing = [r for r, row in ROLES.items() if row["kind"] != "font" and r not in named
                   and r not in FIXED and not any(r.startswith(p) for p in prefixes)]
        self.assertEqual(missing, [], "Paint these through skin.tone or skin.media")


    def test_builtin_themes_read_well(self):
        def light(color):
            parts = [int(color[i:i + 2], 16) / 255 for i in (0, 2, 4)]
            parts = [p / 12.92 if p <= .04045 else ((p + .055) / 1.055) ** 2.4 for p in parts]
            return .2126 * parts[0] + .7152 * parts[1] + .0722 * parts[2]

        def contrast(a, b):
            a, b = sorted((light(a), light(b)))
            return (b + .05) / (a + .05)

        found = re.findall(r'\{id="([\w-]+)",title="[^"]+", --[^\n]+\n\s+colors="([^"]+)"', SOURCE)
        # Released names are permanent. Only add.
        self.assertEqual([name for name, _ in found], ["hearthforge", "frostguard", "wildgrove", "arcane-spire", "tidecaller"])
        groups = {r["group"] for r in ROLES.values() if r["kind"] == "color"} - {"series", "currency"}
        for name, colors in found:
            theme = dict(pair.split("=") for pair in colors.split())
            self.assertEqual(set(theme), groups, name)
            for others, low in (("text", 7), ("heading muted icon", 4.5),
                                ("selection focus info warning error success progress", 3)):
                for group in others.split():
                    self.assertGreaterEqual(contrast(theme[group], theme["surface"]), low, f"{name} {group}")
            for fill in ("row", "control"):
                self.assertGreaterEqual(contrast(theme["text"], theme[fill]), 7, f"{name} {fill}")


if __name__ == "__main__":
    unittest.main()
