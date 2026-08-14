# civic-standards

Shared standards for the civic repos under `ngabantudev`. Not shared code —
shared policy: scope boundary, sourcing discipline, open-source posture, and
new-repo scaffolding.

## What's in it

| Component | Kind | Behavior |
|---|---|---|
| `scope` | skill, model-invoked | Systems-not-individuals boundary |
| `sourcing` | skill, model-invoked | Primary-source hierarchy, provenance, corrections |
| `openness` | skill, model-invoked | Licensing, contributors, dependency policy, a11y |
| `interface` | skill, model-invoked | The shared UI foundation — tokens, theming, map chrome, mobile sheet, a11y floor — plus runnable templates |
| `new-civic-repo` | skill, user-invoked | Scaffolds the shared files into a repo |
| scope tripwire | hook, PreToolUse | Blocks writes introducing individual identifiers |

The four model-invoked skills load automatically when relevant, in every
repo where the plugin is enabled. That is the answer to "stop copying and
pasting" — behavioral standards live here and apply everywhere, and only
files that must physically exist in a repo (LICENSE, CONTRIBUTING, issue
templates, the UI foundation) get scaffolded.

`interface` is the odd one out: it carries both rules and code. The rules load
automatically; the code in `skills/interface/templates/` is copied into a repo
once, at setup, and diverges from there. It was extracted from
`wealldobettermn`, `mndatacenter` and `flockoffmn` after those three
independently arrived at the same token system by cross-referencing each
other's source — which is a sign it should have been one place from the start.

## Install

Local development:

```bash
claude --plugin-dir ~/Desktop/civic/civic-standards
```

Once it works, publish it as its own public repo under `ngabantudev` and add
it as a marketplace so every civic repo installs it the same way.

## The reference shell

`skills/interface/templates/` is both the `interface` skill's template payload
and a runnable Astro app:

```bash
cd skills/interface/templates
npm install
npm run dev          # http://localhost:4321
```

`src/pages/index.astro` exercises the whole foundation at once — identity band,
stat wells, accordion filter rail, the single mobile sheet, the map control
stack. It is the thing to look at when changing the design system, because
responsive layout is not reviewable in a diff.

It also deploys as a Cloudflare Pages project (`wrangler.jsonc`), so every pull
request against this repo gets a preview URL — which is how you check the phone
layout on an actual phone. Nothing else in this repo is deployed; the plugin
itself is skills, hooks and templates.

## Adding a new civic repo

```
/civic-standards:new-civic-repo <repo-name>
```

## Editing standards

Change them here, never in an individual repo's `CLAUDE.md`. The policy block
in each repo is deliberately thin and points back at these skills, so seven
repos cannot drift into seven versions of the same rule.
