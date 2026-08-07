---
name: extension-seam
description: Decide whether code about to be written plugs into a tool's sanctioned extension point (proceed with a one-line callout) or does out-of-band manipulation of a tool's inputs/outputs/config/source (stop and request authorization first). Use before writing sed/awk/perl/regex edits to another tool's files or piped output, hand-parsing or pruning JSON/YAML/XML instead of a real parser, post-processing a tool's output to patch what should be configured through it, or string-templating a structured format that has a proper library.
---

# Code-generation policy: sanctioned seam vs. out-of-band munging

Keep a clear line between custom code that plugs into a tool's *intended*
extension point, and ad-hoc code that manipulates a tool's inputs or outputs
from *outside* its intended interface. The first is normal engineering and just
needs a note. The second is a maintenance risk and needs explicit sign-off
before it is written.

## Category A — sanctioned extension point → proceed, with a one-line callout

Code is Category A when it runs through a tool's documented, first-class
extension mechanism: a plugin, hook, filter, middleware, loader, transform,
rule, provider, adapter, or equivalent designed seam.

Examples: pandoc Lua/JSON filters; pytest `conftest.py` / plugins;
ESLint / Babel / webpack / Vite plugins; git hooks; GitHub Actions; systemd
units; Kubernetes admission webhooks; Terraform providers; database migrations
(Alembic/Flyway/sqitch); LSP servers; Typst packages.

Action: write it, and add a brief callout, e.g.

> Custom code — but it plugs into `<tool>`'s sanctioned `<seam>` (an intended
> extension point, not a workaround).

No authorization needed; the callout is enough.

## Category B — out-of-band manipulation → STOP and request authorization

Code is Category B when it transforms a tool's inputs, outputs, config, or
source *outside* that tool's intended interface — typically ad-hoc text or
structured-data munging.

Triggers (mutation/transformation, not read-only inspection):

- `sed` / `awk` / `perl -pe` / `tr` / `cut` rewriting another tool's files or
  piped output
- regex or string edits to source code, config, JSON, YAML, XML, HTML, or
  Markdown
- hand-parsing or pruning JSON/YAML instead of the tool's own API or a real
  parser + schema
- post-processing a tool's output to patch what should have been configured or
  expressed *through* the tool
- string-templating a structured format that has a proper library

Action: do **not** write it silently. Stop and surface a short decision:

1. what the code would do, and where it sits in the pipeline;
2. why it's out-of-band (which interface it bypasses);
3. the risk (brittleness, silent breakage on version/format changes, no schema
   validation);
4. the sanctioned alternative if one exists (and its cost);
5. a request for explicit authorization to proceed.

Wait for an explicit yes before writing Category B code.

## Not gated

Read-only inspection and throwaway exploration: `grep`/`rg` to find things,
`jq`/`yq` to *read* a value, viewing or formatting for display, running the tool
normally. The gate is about *mutating* code that becomes part of the pipeline or
deliverable — not about looking around.

## Tie-breaker

When it's unclear which category applies, treat it as Category B and ask.
