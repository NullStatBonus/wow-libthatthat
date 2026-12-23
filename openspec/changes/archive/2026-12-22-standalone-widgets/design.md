## Decisions
Use ordinary native frames under the caller’s parent. Share input validation, menus, scroll frames and paint primitives. Host callbacks own decisions and exact values. Preserve stable keys, signed scales, gaps and passive interaction. Reuse resources on render and clear references on dismissal. Keep the gallery local and provide an executable composition sample.

## Risks
Client rendering, focus, scaling and fallback textures require native verification. Consumers feature-detect before swapping a local renderer.
