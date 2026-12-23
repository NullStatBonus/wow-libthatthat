## Decisions
NewCollectionBrowser(parent, source) owns transient layout, query, filters, paths, mode offsets and reusable row pools. Hosts supply groups, lazy children, formatted amounts, localized text, sections, mark access and actions. Only explicit mode changes invoke the host preference callback. Use a single detached detail frame per controller and the same detail renderer inline. Standard settings keep their Ace tree available as fallback.

## Risks and rollback
Keep visual state separate from the database. Render only viewport rows for large collections. Preserve missing and incomplete values. Restore the original opener and package pin together. KeepThat adoption is tracked separately in NullStatBonus/wow-keepthat#63.
