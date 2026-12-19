# Visual roles and keyboard review

[Contract UX-9](UX-CONTRACT.md#ux-9--readability-and-input) · [Issue #59](https://github.com/NullStatBonus/wow-libthatthat/issues/59) · [Working samples](ux-review.html)

| Role | Starting point in the client | Keep visible |
| --- | --- | --- |
| Task heading | GameFontNormalLarge | Item, quantity and exact decision price, or the protection reason |
| Body | GameFontHighlight | Consequence and next step in one complete localized phrase |
| Supporting detail | GameFontHighlightSmall | Scope, freshness, unit or basis. Move secondary details behind an explicit button when needed. |
| Warning | GameFontNormal with plain words | Protection before price. “Leveling” is a category, “Save your gold” is a verdict, “Low ammo” is a warning. |
| Action | Native button with a visible focus indicator | Keep Cancel or Close reachable while the body scrolls. Focus the safe exit on a question. Separate a lasting exception from a one-time choice. |

Start on a 4-unit grid with 8 units inside compact rows, 12 inside a panel and 16 between sections. Compare a 280 × 40 notice with a 320-wide decision. Expand for content and measured font height. Keep native controls, user colors, original links and counts. Pass distinct background, text and icon settings to `ApplySurface`. A zero background removes fill and edges. Check the player’s chosen colors over the actual scene. Browser fixtures use system fonts and synthetic scenes.

## Design selection

Three working alternatives for each surface used the same data. A led with the task, B with the amount, C with the reason. Reviewers applied #50 UX-1–5 and UX-9 independently.

| Surface | agy | Adversarial | Decision |
| --- | --- | --- | --- |
| DDT guard | C | A | A with a pinned summary of the bundle and exact copper. Show which character, item, duration and immediate purchase the third action affects. Keep that protected control in the host. |
| ST review | C | A | A with item name, expected proceeds and protected stack count before committing. |
| KT explanation | C | C | C. The bank recovery step is visible without Shift. Leave sale eligibility to ST. |
| CV notice | B | B | B. Lead with the low count and next step. No implicit navigation. |

At 340 × 380 the original DDT example needed 14 pixels of scrolling in A and 73 in B and C. A put the ST question 16 pixels from the top of its content, compared with 97 in C. In a short German window the lasting exception scrolled the total out of view. Pin item, quantity and copper above the scrolling explanation for both purchase and sale. Verify the amount and safe exit with each committing control focused. The review controls and editor are simulation tools. The native transient notice stays non-blocking.

## Repeat the review

1. Open the HTML in a browser. Try every task at 340, 580 and 940 px, including short heights. Compare English, German, Russian and Chinese. Inspect mixed item names, zero, singular and plural. Turn off color and sound. Check the reason, price, consequence and exit over both backgrounds with fill on and off.
2. Start with keyboard focus on the task. Open Details, enter 121, reject it, press Escape and verify focus returns to Details. Escape again dismisses only the sample. Replay returns focus to the safe exit. Check a valid size, including 120, and scroll to all actions. Ordinary gameplay keys must remain untouched in game.
3. Run `node tests/ux/browser.cjs` with Playwright Core and Chromium. CI uses its installed Chrome. The test exercises 48 task, language and size combinations. Check a 4.5 to 1 text contrast floor on the panel and against the gradient stops at zero background, including grayscale. Inject poor contrast, clipping, covered dismissal and missing focus to verify that the detector fails closed.
4. Record surface, locale, scale, client, build, result and remaining uncertainty. Separate browser geometry from offline Lua and native proof. Test real fonts, Escape layering out of combat, input propagation, item links, mute, opacity, focus return and secure input on both clients. Never approve a real transaction as part of this review.
