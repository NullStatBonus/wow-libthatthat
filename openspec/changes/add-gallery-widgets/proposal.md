## Why

The approved third-party gallery shows eleven tasks that currently need custom controls or repeated event plumbing. Authors need to reuse the behavior without handing the library ownership of their data or interactions with the game.

## What Changes

Add targeted table refresh, grouped persistent menus, variable-height lists, position recovery, item drops, sortable headers, settings reveal, delayed search, selectable history, compact progress and editable paste with preview. Preserve existing defaults and introduce minor 15.

## Capabilities

### New Capabilities

- `interactive-views` covers these opt-in behaviors across addon-owned windows, lists, forms and settings.

### Modified Capabilities

Existing contracts stay valid without new options.

## Impact

One embeddable Lua file, minor and package pins, examples, release checks, older embeds and offline tests on both clients. No dependency, saved data migration or consumer change.
