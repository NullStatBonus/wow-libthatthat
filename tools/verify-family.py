"""Verify six clean, finished checkouts. Run only after development is complete."""
import argparse
from pathlib import Path
from subprocess import check_output, run

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("projects", nargs="?", type=Path, default=Path(__file__).resolve().parents[2],
                    help="parent of the wow-* repositories")
parser.add_argument("--status", action="store_true", help="only check existing local records")
args = parser.parse_args()
roots = [Path(__file__).resolve().parents[1]]
for name in ("checkthat", "keepthat", "sellthat", "closest-vendor", "dontdothat"):
    roots.append((args.projects / ("wow-" + name)).resolve())


def snapshot():
    revisions = {}
    for root in roots:
        if not (root / ".git").exists() or not (root / "tools/verification.mk").is_file():
            raise SystemExit(f"Missing verification checkout: {root}")
        if check_output(["git", "status", "--porcelain"], cwd=root):
            raise SystemExit(f"Commit changes before verification: {root}")
        revisions[root] = check_output(["git", "rev-parse", "HEAD"], cwd=root)
    return revisions


start = snapshot()
if not args.status:
    for root in roots:
        print("Verifying", root, flush=True)
        run(["make", "verify-release"], cwd=root, check=True)
for root in roots:
    print(root.name, flush=True)
    run(["make", "verify-status"], cwd=root, check=True)
if start != snapshot():
    raise SystemExit("A checkout changed during verification")
