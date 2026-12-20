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

.PHONY: pilot-keepthat
pilot-keepthat: verify
	python3 -B pilots/keepthat.py

.PHONY: test-ace
test-ace:
	CT="$(CT)" python3 -B tests/ace.py "$(ACE_LIBS)"

.PHONY: test-inventories test-starter
test-inventories:
	CT="$(CT)" python3 -B tests/inventory_hosts.py

test-starter:
	CT="$(CT)" python3 -B tests/starter.py "$(ACE_LIBS)"

.PHONY: check-startup test-foundation
check-startup:
	python3 -B tests/holdout/startup.py

test-foundation:
	CT="$(CT)" python3 -B tests/foundation/input/run.py --candidate
	CT="$(CT)" python3 -B tests/foundation/providers/run.py
	CT="$(CT)" python3 -B tests/starter/rebuild.py
