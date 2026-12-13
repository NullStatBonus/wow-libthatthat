.PHONY: test test-standard test-ct check-policy check-specs samples

CT ?= ct
test: test-standard test-ct check-policy check-specs

test-standard:
	luajit tests/run.lua
	python3 -B tests/packages.py

test-ct:
	CT="$(CT)" python3 -B tests/checkthat.py

check-policy:
	conftest verify --policy policy
	python3 -B tests/holdout/check.py

check-specs:
	openspec validate --all --strict

samples:
	python3 -B tests/packages.py build

.PHONY: pilot-keepthat
pilot-keepthat: test-standard check-policy check-specs
	python3 -B pilots/keepthat.py
