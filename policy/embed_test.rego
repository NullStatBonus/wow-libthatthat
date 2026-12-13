package main

import rego.v1

test_complete if {
    violations := deny with input as expected
    count(violations) == 0
}

test_missing_fields if {
    every key in object.keys(expected) {
        sample := object.remove(expected, {key})
        violations := deny with input as sample
        count(violations) > 0
    }
}

test_bad_fields if {
    every key in object.keys(expected) {
        every bad in [null, 0, false, [], {}, "unexpected"] {
            sample := object.union(expected, {key: bad})
            violations := deny with input as sample
            count(violations) > 0
        }
    }
}

test_reject_invalid_documents if {
    every sample in [null, false, 1, [], "input", {}, object.union(expected, {"extra": "true"})] {
        violations := deny with input as sample
        count(violations) > 0
    }
}
