---
name: soletheia-app-builder
description: Build and review the Soletheia wallet and its supporting tools. Use for domain models, service and adapter boundaries, Flutter Material UI, routing and localization, Rust integration, and repository skill maintenance.
---

# Soletheia App Builder

Guide development of the developer-oriented Soletheia wallet. The Dart workspace is
`apps/soletheia_wallet`; its Flutter application is `app`, with supporting packages under
`packages`. Resolve these paths relative to the repository root.

Read only the references relevant to the task. Check the current source and diff before applying
examples: paths and APIs can evolve, and existing uncommitted changes may be intentional.
These guides record conventions shared across features. Consult source, configuration and tests
for the current behavior of a particular feature.
Do not infer authorization to implement from a request to discuss a design.

## Reading conventions

- **DO**: expected rule; departures need a concrete reason.
- **DON'T**: avoid the stated approach within its defined scope.
- **PREFER**: recommended default; alternatives may fit the context.
- **AVOID**: usually unsuitable; exceptions need a practical benefit.
- **CONSIDER**: optional guidance for the stated circumstances.

Each directive has paired **Good** and **Bad** fenced examples. DO, PREFER, and CONSIDER put
Good first; DON'T and AVOID put Bad first. Examples are focused excerpts, not complete programs.
When updating this skill, preserve the rationale while updating obsolete examples. Do not convert
a one-time cleanup, an omitted feature, or a temporary platform limitation into a permanent ban.

## Reference map

For hand-written Dart, use the local [Effective Dart skill](../effective-dart/SKILL.md)
alongside the project conventions below.

- [Domain modeling](references/domain-modeling.md) for protocol field names, value objects, variants and open-ended attributes.
- [Services](references/services.md) for dependency injection, transactions, shared reads, automatic retry with backoff and partial recovery.
- [Structure](references/structure.md) for files, modules, barrels, naming, Dart enum and Freezed variant formatting, provider generation and error contracts.
- [Routing](references/routing.md) for typed routes, branches and shell ownership.
- [UI](references/ui.md) for ViewModel-owned data subscriptions, retry indicators, Material components, responsive layout and draft state.
- [Localization](references/localization.md) for ARB keys, translator context and message reuse.
- [Rust](references/rust.md) for Rust service errors, the FFI facade and generated integration.
- [Skill authoring](references/skills.md) for reusable rules, paired examples and reference maintenance.

## Verification

Choose checks for the changed behavior. From `apps/soletheia_wallet/app`, use
`flutter gen-l10n` after ARB changes and `dart run build_runner build --workspace` after changes
to Freezed, Riverpod or typed-route inputs. Run formatting, `flutter analyze`, and relevant tests.
For a Flutter UI change with an active debug session, hot reload the target app and exercise the
changed behavior. Use hot restart when the change requires reinitialization. For responsive
changes, also resize across the affected breakpoint in both directions while the affected view is
open. Check selection, navigation and scroll position where applicable. If live interaction is
unavailable, report which behavior was covered by widget tests and which remains unverified.
For Rust changes, use the current workspace toolchain and the checks configured in the Rust workflow.
Do not hand-edit generated outputs to make checks pass or broaden a task into CI changes.
