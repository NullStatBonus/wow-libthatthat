-- Existing embeds must keep working without any Ace modules.
local lib = LibStub("LibThatThat-1.0")
local calls = 0
local view, why = lib.NewSettingsWindow({app="Fixture", title="Settings",
    pages={{id="home",title="Home"}}, fallback=function(id)
        assert(id=="home")
        calls=calls+1
    end})
assert(not view and why and calls==0)
local missing,reason = lib.NewSettingsWindow({app="Fixture",title="Settings",
    pages={{id="profiles",title="Profiles"}}})
assert(not missing and reason=="home")
print("settings capability check passed")
