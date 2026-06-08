# Excalidraw element schema (authoring reference)

Copy a skeleton, change `id`, `x`, `y`, `width`, `height`, `text`, and colors. Every element
needs the boilerplate fields shown (the renderer expects them). Coordinates are in canvas
pixels; `x`/`y` is the top-left corner.

## File wrapper

A `.excalidraw` file is one JSON object:

```json
{
  "type": "excalidraw",
  "version": 2,
  "source": "https://excalidraw.com",
  "elements": [ /* elements go here, in draw order */ ],
  "appState": { "gridSize": null, "viewBackgroundColor": "#ffffff" },
  "files": {}
}
```

## Common boilerplate (present on every element)

`angle:0, strokeColor, backgroundColor, fillStyle:"solid", strokeWidth:2,
strokeStyle:"solid", roughness:1, opacity:100, groupIds:[], frameId:null, seed, version:1,
versionNonce, isDeleted:false, boundElements, updated:1, link:null, locked:false`.
Give every element a unique `id`, and any unique integers for `seed` / `versionNonce`.

## Rectangle / ellipse / diamond

Set `"type"` to `rectangle`, `ellipse`, or `diamond`. `roundness:{ "type":3 }` gives rounded
corners (use `null` for sharp).

```json
{ "id":"box1", "type":"rectangle", "x":80, "y":80, "width":200, "height":90,
  "angle":0, "strokeColor":"#1e1e1e", "backgroundColor":"#a5d8ff", "fillStyle":"solid",
  "strokeWidth":2, "strokeStyle":"solid", "roughness":1, "opacity":100, "groupIds":[],
  "frameId":null, "roundness":{"type":3}, "seed":1001, "version":1, "versionNonce":1001,
  "isDeleted":false, "boundElements":[{"id":"box1-label","type":"text"}], "updated":1,
  "link":null, "locked":false }
```

## Text bound inside a shape (a labeled box)

The shape lists the text in its `boundElements`; the text points back via `containerId`.
Center the text on the shape and let `verticalAlign:"middle"` handle placement.

```json
{ "id":"box1-label", "type":"text", "x":110, "y":110, "width":140, "height":25,
  "angle":0, "strokeColor":"#1e1e1e", "backgroundColor":"transparent", "fillStyle":"solid",
  "strokeWidth":2, "strokeStyle":"solid", "roughness":1, "opacity":100, "groupIds":[],
  "frameId":null, "roundness":null, "seed":1002, "version":1, "versionNonce":1002,
  "isDeleted":false, "boundElements":null, "updated":1, "link":null, "locked":false,
  "text":"API server", "fontSize":20, "fontFamily":1, "textAlign":"center",
  "verticalAlign":"middle", "containerId":"box1", "originalText":"API server",
  "lineHeight":1.25 }
```

Standalone text (a free label): same element with `"containerId":null` and `textAlign:"left"`.

## Arrow (optionally bound to shapes)

`points` are relative to the arrow's own `x`/`y`. For a plain connector, set bindings to
`null`. To glue the arrow to shapes so it follows them when moved, set `startBinding` /
`endBinding` to `{ "elementId":"<shape id>", "focus":0, "gap":4 }` and add the arrow's id to
each shape's `boundElements`.

```json
{ "id":"arrow1", "type":"arrow", "x":280, "y":125, "width":160, "height":0,
  "angle":0, "strokeColor":"#1e1e1e", "backgroundColor":"transparent", "fillStyle":"solid",
  "strokeWidth":2, "strokeStyle":"solid", "roughness":1, "opacity":100, "groupIds":[],
  "frameId":null, "roundness":{"type":2}, "seed":1003, "version":1, "versionNonce":1003,
  "isDeleted":false, "boundElements":null, "updated":1, "link":null, "locked":false,
  "points":[[0,0],[160,0]], "lastCommittedPoint":null,
  "startBinding":null, "endBinding":null, "startArrowhead":null, "endArrowhead":"arrow" }
```

A `line` is the same as an arrow with `"type":"line"` and both arrowheads `null`.

## Renderer limitations (important — the local PNG renderer is node-canvas)

The default renderer (`@vraksha/excalidraw-cli`) is fast and offline but does **not**
implement every Excalidraw feature. Author around these or the element silently won't draw:

- **No multi-point / elbow arrows.** An arrow with more than 2 `points` collapses or
  disappears. Keep arrows to a single straight segment (`points:[[0,0],[dx,dy]]`).
- **No `type:"line"` elements.** Plain lines don't render. For a headless connector use
  `type:"arrow"` with `startArrowhead:null` and `endArrowhead:null`.
- **To draw a routed/elbow connector** (e.g. a feedback loop back under a row), compose it
  from several straight 2-point `arrow` segments — a vertical down-leg, a horizontal
  back-leg, and a vertical up-leg with the arrowhead — rather than one multi-point arrow.

When in doubt, render and **look**: an element that doesn't appear is almost always an
unsupported feature, not a coordinate bug.

## Color palette (Excalidraw defaults)

- Strokes / text: `#1e1e1e` (black), `#e03131` (red), `#2f9e44` (green), `#1971c2` (blue),
  `#f08c00` (orange)
- Fills (light): `#a5d8ff` (blue), `#b2f2bb` (green), `#ffec99` (yellow), `#ffc9c9` (red),
  `#d0bfff` (violet), `#eaddd7` (tan), `transparent`

## Layout heuristics

- Horizontal pitch ~220px between box left-edges; vertical pitch ~140px between rows.
- Default box ~200×90; give text boxes ~30px horizontal padding inside the shape.
- After rendering, **look at the PNG** and nudge `x`/`y` to fix overlaps — that loop is the
  point of keeping the source as JSON.
