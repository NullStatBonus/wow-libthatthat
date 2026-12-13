# Verification

All three tasks covered. tests/checkthat.py verifies both manifests in temporary installs, checks both clients in each report and requires strict HIGH confidence with interaction and test counts. CheckThat 1.4.0 exercised 16 passing cases on builds 1.15.9.71313 and 1.60.1.71309. No skipped cases, handled errors or unmodeled stubs.

policy/embed_test.rego covers complete, missing, malformed and unexpected evidence. The OPA query returned the expected decision for all 48 batched inputs. Conftest verified the tests and evaluated the eight observations from tests/holdout/observe.lua. tests/holdout/check.py rejected five separate injected regressions with their corresponding field failures. This is an independent local holdout, with no external policy store or network access required.
