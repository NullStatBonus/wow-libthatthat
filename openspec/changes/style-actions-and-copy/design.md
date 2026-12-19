## Context

The same LibStub provider may be used by every addon. The owner reviewed A, B and C in a browser on the SellThat log, KeepThat export and Profiles, and chose B by default with all three available to authors.

## Goals / Non-Goals

Preserve the existing constructors, snapshots, keyboard behavior and native controls. No saved preferences, global theme, profile changes or editing of third-party source.

## Decisions

Use a style on the owning window or parent, inherited by child commands at construction. Keep plain navigation, cards and item rows distinct. Use frame textures and a gold rule with existing fonts. Borrow Ace edit controls inside a private pooled container with the standard LTT header. Keep host selection and diagnostics out of the window layer.

For #71, make shared roots top-level frames with flattened rendering. Reorder only visible LTT windows, reserving 32 levels per window for controls including the raised inspector. Watch mouse presses only during overlap-capable sessions with two or more windows. Keep confirmations in the higher dialog stratum. Drop hidden owners before Ace returns their controls to the pool.

## Risks / Trade-offs

Strip borrowed scripts, content and focus before pool return. Exercise simultaneous copy owners and compact forms. Verify native rendering, scale and clipboard behavior separately.

## Migration Plan

Upgrade independently to minor 13. Existing callers get Raised Steel. Restore the previous embed and adapter together for rollback, including coverage with a newer provider still active.
