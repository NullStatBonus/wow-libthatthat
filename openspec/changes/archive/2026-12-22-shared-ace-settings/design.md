## Context

The approved five-addon study uses an emblem and neutral title, current scope, fixed actions, dark surfaces, compact rows, grouped navigation, gold selection stripe and marked cards. Use the same treatment for dedicated addon panels. Do not skin Blizzard or unrelated AceGUI widgets.

## Decisions

- NewSettingsWindow(host) exposes Open, Select, Refresh and Close. Provide the registered AceConfig app and ordered page descriptors. A path identifies an existing group. A custom renderer receives an isolated body and width. A fallback opens the original page. The consumer supplies localized text, scope, guide, undo, icons and data.
- Use AceConfigRegistry notifications and AceConfigDialog's original info paths, inheritance, validation, dynamic values, visibility, confirmations and edit callbacks. Use a versioned private AceGUI container and layout for presentation. Never mutate registered options. From minor 16 mount NewProfilesPage for named profiles. Never display the AceDBOptions group. Do not synthesize DB defaults.
- A single column replaces the sidebar on narrow screens. The active pane scrolls independently. Preserve scroll and editing focus on routine refresh. Keep unsupported content on its existing renderer.
- No constructor, navigation, resize, notification or close may call a settings setter. Preserve false, zero, aliases, unknown fields and profile-specific data. Consumer actions execute once. Independent embeds share only versioned library and widget registrations.

## Migration and rollback

Record the original entry points, defaults and read/write paths first. Compare isolated copies and saved fixtures. Opt into one page at a time behind a capability check. Only ordinary pages may reach the old UI on missing services, incompatible pages or build failure. Restore original entry points and the prior embed together and reload. No SavedVariables conversion or cleanup. Preserve profiles when rolling back.

## Consumer boundaries

- SellThat uses Settings.Open/Resolve, SelectPreset, Undo, live bag and budget summaries, integration children, native profile handlers and custom report views.
- KeepThat registers Options.Tree, has AceDB profile scope, immediate public-key setters, dynamic searches, profession groups, per-item filters, previews and guide actions.
- CheckThat retains plans, runner, debug data and custom checklist. Its AceDBOptions handlers apply to preferences only.
- Don’t Do That retains Options.Root, test-mode locks, per-character progress, purchase guards and confirmations. Use its wrapped AceDBOptions handlers.
- Closest Vendor retains Options.lua, character settings, material lists, waypoint decisions, routing and tracker. No new account profiles.
