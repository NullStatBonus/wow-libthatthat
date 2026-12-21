## Context

A registered options table may remain an addon's source of truth after its UI moves to LTT. Some hosts have no registry at all.

## Goals / Non-Goals

Share routes and interaction. Leave storage, gameplay, slash aliases, translations and eligibility with the host. Exclude automatic conversion of arbitrary options and all Ace-rendered Profiles.

## Decisions

The launcher resolves known IDs on a single window. An optional registry controller scopes subscriptions to an app. The native form page binds only fields the author names. Reuse form rows, navigation, confirmation and recovery. Wrap is the default. Authors can opt a longer group into inline disclosure. Scope and target must survive confirmation. Never call a second dialog.

## Risks / Trade-offs

Game categories and Ace registration may outlive the owner. Retire callbacks on release. Dynamic trees can invalidate a draft or decision. Check identity and close stale actions. Compare notification overhead separately from rendering and simulated frame costs.

## Migration Plan

Qualify registration separately from field binding. Preserve direct native renderers and the legacy API. Change consumer pins after release qualification.
