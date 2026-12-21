package layout

import rego.v1

test_layout_both_clients if {
    result := deny with input as {"era": required, "forever": required}
    count(result) == 0
}

test_layout_rejects_incomplete_evidence if {
    for_both := {"era": required, "forever": required}
    every bad in [null, false, "ok", [], {}, 1, {"unknown": true}] {
        rejected_root := deny with input as bad
        count(rejected_root) == 2
    }
    every client in ["era", "forever"] {
        missing := object.remove(for_both, [client])
        rejected := deny with input as missing
        count(rejected) == 1
        every id in ["command-fit", "sound-fit", "trigger-fit"] {
            without := [name | some name in required; name != id]
            omitted := deny with input as object.union(missing, {client: without})
            count(omitted) == 1
        }
        fewer := array.slice(required, 1, count(required))
        every bad in [null, 1, true, "ok", {}, [], fewer, array.concat(required, ["fields"]),
                      array.concat(fewer, ["actions"]), array.concat(fewer, [null])] {
            altered := object.union(missing, {client: bad})
            invalid := deny with input as altered
            count(invalid) == 1
        }
    }
}
