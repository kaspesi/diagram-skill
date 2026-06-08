---
name: diagram-skill
description: Create, edit, render, and iteratively refine diagrams for a project. THE default diagram tool — use whenever asked to create, draw, make, or render a diagram, chart, graph, flowchart, sequence diagram, architecture or data-flow visualization, turn a description into a diagram, or render / iterate on an existing diagram file (including anything for a gallery, README, or showcase). Primary backend is Excalidraw (.excalidraw → PNG, rendered locally with no browser / network / Docker). Mermaid (.mmd) is a LEGACY fallback, used ONLY when handed an existing .mmd file or when the user explicitly asks for Mermaid / an inline-in-Markdown ```mermaid text block.
argument-hint: "[diagram description, or path to an existing .excalidraw / .mmd to render]"
allowed-tools: Read, Write, Edit, Bash, Skill, ToolSearch
---

# diagram-skill

One tool-agnostic skill for diagrams. It creates and renders **Excalidraw** by default, and
keeps **Mermaid** as a legacy fallback. Backends live under `backends/`; a dispatcher
(`scripts/render.sh`) routes a source file to the right backend by its extension.

## Backend routing

- **Excalidraw — THE tool (default).** For any request to create / draw / make / render a
  diagram, chart, graph, flowchart, or architecture visual, author and render Excalidraw.
- **Mermaid — legacy fallback.** Use ONLY when (a) you are handed an existing `.mmd` /
  `.mermaid` file to render, or (b) the user explicitly asks for Mermaid or an inline
  ` ```mermaid ` text block in Markdown. Never reach for Mermaid on a generic "make a diagram".

## Hard rules (both backends)

- **Write only inside the current project**, in `docs/diagrams/` (create it if missing).
  Never write to `/tmp`, the home directory, or this skill's directory.
- **Never upload a diagram to a public host.** Rendering is local; share via the `serve-image`
  / `serve-gallery` skills over Tailscale.
- The source file (`.excalidraw` / `.mmd`) is the **source of truth** — committed and editable.

## Files

- Source: `docs/diagrams/<name>.excalidraw`  (or `.mmd` for the legacy path)
- Render: `docs/diagrams/<name>.png`

## Rendering (either backend)

```bash
bash "${CLAUDE_SKILL_DIR}/scripts/render.sh" docs/diagrams/<name>.excalidraw
# routes by extension: .excalidraw → Excalidraw backend, .mmd / .mermaid → Mermaid (legacy)
```

## Excalidraw workflow (the default)

1. **Author / edit** `docs/diagrams/<name>.excalidraw` (JSON). Copy skeletons from
   [backends/excalidraw/element-schema.md](backends/excalidraw/element-schema.md); lay elements
   on a grid with generous gaps. To edit an existing diagram, Read it then Edit (move / resize /
   recolor / add elements; keep `id`s stable so bindings survive).
2. **Render** with the dispatcher above → PNG.
3. **Inspect — the loop.** Read the rendered PNG and actually look: overlapping boxes, text
   spilling out of a container, arrows missing targets, uneven spacing, bad contrast.
4. **Refine.** Edit the JSON, re-render, Read again. Repeat until it looks right. The source is
   JSON so you adjust, not redo. (Renderer limits — no multi-point / elbow arrows, no `line`
   type — are documented in element-schema.md.)
5. **Share (optional)** via `serve-image` / `serve-gallery` / `show-me` with the PNG path.

Need true SVG or pixel-exact fidelity? `backends/excalidraw/render.sh` exposes a
`RENDER_BACKEND` hook for a future headless-Chromium backend; off by default to keep the loop
fast and dependency-light.

## Mermaid workflow (legacy)

Use only per the routing rule above.
1. Write Mermaid to `docs/diagrams/<name>.mmd` (see
   [backends/mermaid/examples.md](backends/mermaid/examples.md)).
2. Show it inline in your reply as a fenced ` ```mermaid ` block — GitHub / Obsidian / VS Code
   render it natively, no image needed.
3. If an image is wanted, render via the dispatcher → PNG / SVG (uses `mmdc` + headless Chrome,
   with an `npx` fallback on first run).

## Adding a backend later

Create `backends/<name>/render.sh <input> [output]` (writes an image, nothing outside the
project), add one extension → backend line to `scripts/render.sh`, and a routing note above.
