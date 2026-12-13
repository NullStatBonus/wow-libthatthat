-- Existing embeds must keep working without any Ace modules.
local lib = LibStub("LibThatThat-1.0")
local calls = 0
local view, why = lib.NewSettingsWindow({app="Fixture", title="Settings",
    pages={{id="home",title="Home"}}, fallback=function(id)
        assert(id=="home")
        calls=calls+1
    end})
assert(not view and why and calls==0)
print("settings capability check passed")
