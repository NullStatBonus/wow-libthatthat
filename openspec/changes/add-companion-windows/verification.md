# Verification

`make test` passed. Packaged hosts passed direct and XML loads in both orders. The frame doubles cover input rejection, bounds at different host scales, missing geometry, background and minimum layout. CheckThat ran eight cases per host and client (Vendor and Warning, Era and Forever) at HIGH confidence. Companion cases exercised both sides, two windows on one side, overflow switching, dismissal, host reopening, no available edge, navigation, footer callbacks and tutorial cleanup. CheckThat stores width changes without dispatching OnSizeChanged, so the resize case invokes that script directly.

Live WoW checks remain for dragging the host, display scale changes, scrolling, combat and native frame visibility. The sample does not execute trades.
