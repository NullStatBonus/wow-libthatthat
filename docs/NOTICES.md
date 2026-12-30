# Alerts and shared space

[Player contract UX-4 and UX-5](UX-CONTRACT.md#ux-4--independent-notices-and-sound) · [#54](https://github.com/NullStatBonus/wow-libthatthat/issues/54) · [#55](https://github.com/NullStatBonus/wow-libthatthat/issues/55)

## Effective preferences

Keep saved keys, routing, cooldown and condition identity in each host. Inspect the raw profile before applying defaults. Convert once. An existing channels record wins on both subsequent loads, including false. The [example](../samples/Notices.lua) accepts the host’s effective legacy fields. These are test inputs, never a new SavedVariables format required by LTT.

| Legacy state | Screen | Sound eligibility | Recap | Unchanged |
| --- | --- | --- | --- | --- |
| DDT alerts false, either banner value | Off | Off | Old chat | Purchase guard |
| DDT alerts on or missing, banner false | Off | On | Old chat | Purchase guard |
| DDT both on or missing | One chosen style | On | Old chat | Purchase guard |
| CV autoNotice false | Off | Off | Old chat | Tracker, restock, routes |
| CV autoNotice true or missing | One chosen style | On | Old chat | Tracker, restock, routes |
| KT toast false or missing | Off | Off | None added | Inventory and marks |
| KT toast true | Toast | On | None added | Inventory and marks |

DDT and CV keep explicit style, default to Toast on new installs and Warning for an old profile missing style. Old chat defaults on and explicit false stays off. Keep DDT's sound and channel (defaults raidwarning and Master), CV's whisper or saved sound with the original client routing, and KT's auction or saved sound with Master or SFX. Preserve None, muted routes and missing selections without playing a substitute in the example. Eligibility alone never plays a sound. Native host fallback policies need separate adoption checks.

Run `/lttux` → **Alerts**. Low ammo starts as recap only. Repeat it, resolve it, turn on visuals and repeat. Change style or disable visuals to clear the old display. Try Play with the selected channel, None, a muted channel and an unavailable sound. Only an available selection plays once. Play does not enable live audio. Counters simulate chat and questions. The purchase question still opens with everything off. Each event uses one style and at most one cue. A rejected deferred event releases its key, repeated repaints coalesce and distinct purchases have distinct IDs.

## Bounds report

[Owner fixture](../tests/communications/test_layout.lua) · [Public fixture](../tests/release/test_notices.lua) · [Older reproduction](../tests/consumers/test_hosts.lua)

CheckThat 1.9.0 Era and Forever, both load orders, at 0.25 s after issuing all three preview commands. It measures text with real font sizes. UIParent units from the top, heights rounded up. X is relative to center. The original KT pin 08dec92 gave 140–187 in CheckThat 1.5.0.

| Command and pin | Horizontal span | Vertical span | Collision |
| --- | --- | --- | --- |
| `/kt preview toast` cbccea5 | −140 to +140 | 140–184 | DDT |
| `/ddt preview toast` a14f445 | −160 to +160 | 160–245 | KT, CV |
| `/cvn preview notice` 64f26c6 | −140 to +140 | 200–271 | DDT |
| DDT candidate Y −288 | −160 to +160 | 288–373 | Neither at this size |

Repeating the previews at the candidate offset stays clear at 0.10 and 0.25 s. The test reloads a deliberate Y −140 overlap and resets DDT alone. A real DDT warning survives sample cancellation. [DDT #122](https://github.com/NullStatBonus/wow-dontdothat/issues/122) owns the production change. No existing position is migrated by LTT.

**Host gaps at the DDT pin.** The reverse order fails. Calling ShowSample after Show takes over the live warning and HideSample can then dismiss it. A missing sound, including an unrecognized "none" key, can fall through to raidwarning when it is available. The owner test pins both observations with a controlled resolver. At adoption, check live ownership before showing a sample and suppress missing or silent keys before entering the host fallback. Verify the new behavior before removing these negative controls.

## When space runs short

Both reviewers chose **B** from three browser trials. A staggered center fits ordinary 1280 × 900 previews. It conflicts on a translated 940 × 540 burst. B separates the corners and kept that burst clear. C deferred all three unnecessarily. At 580 × 420 and 200%, even B needs a width limit and a host-local fallback. This sample layout tests independent defaults and uses no shared registry or positioning service. Contract v2 allows the optional shared notice bus from [#110](https://github.com/NullStatBonus/wow-libthatthat/issues/110), which is not released yet.

Run `/lttux` → **Corners**. Compare ordinary and translated bursts with the sample purchase open. The public fixture measures actual scaled LTT rows at 1280 × 900, 940 × 540 and 580 × 420 at 50%, 100% and 200%, with all three or each pair. It includes glide at entry, 0.10 and 0.25 s, two displayed loot rows, promotion of the third after four seconds, expiry and early cancellation. Every displayed row stays within bounds, mouse disabled, clear of other rows and the reserved centered question. A separate check measures both real confirmation buttons. Hidden queues stop updating.

Drop samples and stale messages first. Defer upper-left loot on a narrow screen, then the upper-right advisory if its own vertical space is exhausted. Use a compact lower-left verdict when full detail would cover the decision. Below room for even that line, or outside the tested dimensions and centered prompt envelope, simultaneous display is unsupported. Keep the question and its reason accessible. Hosts recheck live conditions before any replay. Custom overlaps are intentional.

**Native checks pending on both clients.** Check channel audibility, fonts, wrapping, scale, click-through, long translations, Escape and both buttons over real backgrounds. Record host, client, scale, locale, saved position, bounds and any blocked action. Offline geometry cannot establish native clicks or sound.
