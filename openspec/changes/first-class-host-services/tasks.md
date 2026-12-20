# Tasks

## 1. Verify current behavior

- [x] 1.1 Reproduce the first eight audited paths and decision safety with inert data on both clients.
- [x] 1.2 Review the baseline and the interactive M1 alternatives against UX-1, UX-2, UX-6, UX-9 and UX-10. Record owner approval before runtime implementation.

## 2. Isolate input and presentation

- [ ] 2.1 Reproduce and fix keyboard capture with negative controls. Exercise merchant cancellation, busy owners, double activation and #87 combat reuse.
- [ ] 2.2 Isolate the legacy settings bridge. Verify LTT-only screens and the unchanged Profiles flow.
- [ ] 2.3 Support native copy and compose import, draft validation, selection and dismissal.

## 3. Generate and validate hosts

- [ ] 3.1 Generate minimal managed settings, native and AceAddon loaders. Verify registration and cleanup.
- [ ] 3.2 Verify packaged Foundry services with the same feature and a separate populated existing-store fixture.
- [ ] 3.3 Validate inventory order, required dependencies and failure behavior with Rego and negative package mutations.
- [ ] 3.4 Run the M1 provider matrix, previous CheckThat plans and rollback, record both simulated clients and the live handoff. Obtain the milestone review.
