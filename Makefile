.DEFAULT_GOAL := test
.PHONY: verify test test-standard test-ct check-policy check-specs samples

CT ?= ct
verify: test-standard check-policy check-specs
test: test-standard test-ct check-policy check-specs

test-standard:
	luajit tests/run.lua
	python3 -B tests/packages.py
	python3 -B -m unittest discover -s tests -p "test_*.py"

test-ct:
	CT="$(CT)" python3 -B tests/checkthat.py
	CT="$(CT)" python3 -B tests/release_check.py

.PHONY: test-consumers
test-consumers:
	CT="$(CT)" python3 -B tests/consumers.py

check-policy:
	conftest verify --policy policy
	python3 -B tests/holdout/check.py

check-specs:
	openspec validate --all --strict

samples:
	python3 -B tests/packages.py build/samples

.PHONY: test-ace
test-ace:
	CT="$(CT)" python3 -B tests/ace.py "$(ACE_LIBS)"

.PHONY: test-inventories test-starter
test-inventories:
	CT="$(CT)" python3 -B tests/inventory_hosts.py

test-starter:
	CT="$(CT)" python3 -B tests/starter.py "$(ACE_LIBS)"

# Every build on main since minor 18, live under this tree, on both clients.
.PHONY: test-compat
test-compat:
	cd tests && python3 -B -m unittest test_compat test_design
	CT="$(CT)" python3 -B tests/mixed.py
	CT="$(CT)" python3 -B tests/pair.py

# Two addons and a plan that check an upgrade in game. Run them before each release.
.PHONY: pair
pair:
	CT="$(CT)" python3 -B tests/pair.py --install

# Every addon of the owner with !LTTLatest. Required before each release.
PROJECTS ?= ..
.PHONY: acceptance
acceptance:
	CT="$(CT)" python3 -B tests/acceptance.py "$(PROJECTS)" $(ACCEPTANCE)

.PHONY: check-startup test-foundation
check-startup:
	python3 -B tests/holdout/startup.py

test-foundation:
	CT="$(CT)" python3 -B tests/foundation/input/run.py --candidate
	CT="$(CT)" python3 -B tests/foundation/providers/run.py
	CT="$(CT)" python3 -B tests/starter/rebuild.py

.PHONY: ci test-fast test-full integration test-browser
export FOCUS
test-fast:
	@test -n "$$FOCUS" || { echo "Set FOCUS to a CheckThat test name" >&2; exit 1; }
	CT="$(CT)" python3 -B tests/checkthat.py --focus

ci: test-standard check-policy check-startup test-compat
	shasum -a 256 -c SHA256SUMS
	CT="$(CT)" python3 -B tests/release_check.py --smoke
	@set -eu; d=$$(mktemp -d); trap 'rm -rf "$$d"' EXIT; \
	python3 tools/embed.py "$$d/embed" --revision "$$(git rev-parse HEAD)"

# Cache the checksum-pinned Ace3 and Foundry archives that make ci uses offline.
.PHONY: setup
setup:
	@set -eu; d=$$(mktemp -d); trap 'rm -rf "$$d"' EXIT; \
	for preset in ace3 foundry; do python3 -B tools/starter.py Probe "$$d/$$preset" --preset $$preset; done
	@for tool in luajit conftest "$(CT)"; do command -v "$$tool" >/dev/null || echo "make ci also needs $$tool"; done

# Copy the agent skill to a user-scope skills folder. AGENT is claude (default), codex, agy, all or a list.
# SKILL_DIR overrides AGENT with an explicit folder.
.PHONY: install-skill
install-skill:
	@AGENT="$(AGENT)" SKILL_DIR="$(SKILL_DIR)" sh tools/install-skill.sh

test-browser:
	@set -e; for script in ux/browser quickstart/browser foundation/browser foundation/style foundation/settings foundation/tracker foundation/report foundation/decision; do \
		node tests/$$script.cjs; \
	done

integration:
	@test -d "$(ACE_LIBS)" && test -d "$$LTT_CACHE" && test -d "$$CT_UI_SOURCE_ERA" && test -d "$$CT_UI_SOURCE_FOREVER" || { echo "Prepare Ace, starter cache and both UI sources per CONTRIBUTING.md" >&2; exit 1; }
	$(MAKE) test-ct test-starter test-foundation test-ace
	CT="$(CT)" python3 -B tests/quickstart/check.py "$(ACE_LIBS)"
	CT="$(CT)" python3 -B tests/release_check.py --ace "$(ACE_LIBS)"

test-full: test-browser integration

include tools/verification.mk
