package startup

import rego.v1

# Applies only to newly generated starters. Legacy embeds have their own contract.
base := ["Libs/LibStub/LibStub.lua", "Libs/LibThatThat-1.0/LibThatThat-1.0.lua",
        "Libs/LibThatThat-1.0/Versions.lua"]
storage := ["Libs/CallbackHandler-1.0/CallbackHandler-1.0.lua", "Libs/AceDB-3.0/AceDB-3.0.lua"]
managed := ["Locales.lua", "ProfileActions.lua", "Main.lua", "Loader.lua"]

loader := [] if input.preset == "native"

loader := ["Libs/AceAddon-3.0/AceAddon-3.0.lua"] if {
    input.preset == "ace3"
    input.events == false
}

loader := ["Libs/AceAddon-3.0/AceAddon-3.0.lua", "Libs/AceEvent-3.0/AceEvent-3.0.lua"] if {
    input.preset == "ace3"
    input.events == true
}

loader := ["Libs/Foundry-1.0/Foundry.lua", "Libs/Foundry-1.0/Modules/Events.lua",
           "Libs/Foundry-1.0/Modules/Lifecycle.lua"] if input.preset == "foundry"

order := array.concat(base, ["Locales.lua", "Main.lua", "Loader.lua"]) if {
    input.preset == "tracker"
    input.events == false
}

order := array.concat(array.concat(base, storage), array.concat(loader, managed)) if {
    is_boolean(input.events)
}

valid if {
    is_object(input)
    input.scripts == {"Vanilla": order, "Camelot": order}
}

deny contains "Expected one provider, minimal dependencies and identical ordered scripts for both clients" if {
    not valid
}
