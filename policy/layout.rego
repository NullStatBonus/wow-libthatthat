package layout

import rego.v1

# Stable IDs from the two fresh CheckThat runs. Never infer coverage from totals.
required := [
    "about-layout", "about-options", "about-refresh", "about-summary", "actions",
    "command-fit", "copy-fill", "fields", "heading", "history-fill", "layout-scope",
    "nav-focus", "nav-options", "nav-overflow", "nav-rows", "outcomes",
    "paste-fill", "plain-tracker", "profile-display", "question-order",
    "quiet-tabs", "section-actions", "sound-fit", "trigger-fit",
]

deny contains msg if {
    some client in {"era", "forever"}
    not complete(client)
    msg := sprintf("Expected every layout case exactly once on %s", [client])
}

complete(client) if {
    is_object(input)
    is_array(input[client])
    sort(input[client]) == required
}
