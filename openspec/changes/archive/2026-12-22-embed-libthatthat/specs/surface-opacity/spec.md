## Purpose
Make decoration disappear at zero while preserving independent content opacity.

## ADDED Requirements

### Requirement: Explicit layers
ApplySurface SHALL preflight normalized finite background, text and icon levels and supplied roles, dispatch only explicit targets and report failures.

#### Scenario: Repaint
- **WHEN** background crosses zero or new regions join at unchanged levels
- **THEN** repaint all supplied roles, hide or restore only dedicated decoration and preserve parent fade, scale and semantic visibility

#### Scenario: Invalid or failed paint
- **WHEN** inputs are invalid or rendering throws
- **THEN** reject invalid requests before dispatch and report partial render errors for host repaint
