<!-- keywords: MulleGraphicsJS, MulleJS, CGContext, cgContext, loadImage, Math, CGPoint -->
# mulle-graphics-js

Use this topic when you are changing the JavaScript-facing drawing bridge or embedding a `MulleJS` script into a MulleUI/MulleGraphics view. In this repository the recurring public surfaces are the `MulleJS` canvas bridge, the MulleUI object bridge, and the small math/layout helpers around them.

## Understand first

```bash
mulle-sde howto show coder mulle-graphics-js
mulle-sde api apropos MulleGraphicsJS
mulle-sde api cat class MulleJS
mulle-sde code search cgContext
mulle-sde code search loadImage
```

## Main local families

| Scenario | Use | Start with |
| --- | --- | --- |
| Run a JS drawing script inside a layer | `MulleJS(Canvas)` plus `$('cgContext')` | `demo/src/main-demo.m`, `demo/demo.js`, `src/MulleJS+Canvas.m`, `src/mulle-js-cgcontext.m` |
| Bridge native objects, images, and frame state into JS | `MulleJS(MulleUI)`, `$`, `loadImage`, `$('CGContext')` | `demo/src/main-rounded-rectangles.m`, `demo/rounded-rectangles.js`, `src/MulleJS+MulleUI.h`, `src/MulleJS+MulleUI.m` |
| Use script-side math and geometry helpers | `MulleJS(Math)`, `MulleJS(Layout)`, `Math.*`, `cgDegToRad` | `src/MulleJS+Math.m`, `src/mulle-js-math.h`, `src/MulleJS+Layout.m`, `src/mulle-js-layout.c` |

## Local references

- `README.md`
- `asset/dox/TOC.md`
- `src/MulleJS+Canvas.h`
- `src/MulleJS+MulleUI.h`
- `src/mulle-js-cgcontext.h`
- `src/mulle-js-math.h`
- `src/mulle-js-layout.h`
- `demo/src/main-demo.m`
- `demo/src/main-rounded-rectangles.m`
- `demo/demo.js`
- `demo/rounded-rectangles.js`

## Local workflow

- Native code seeds one `MulleJS` instance per draw with a raw `cgContext`, the Objective-C `CGContext`, and any extra inputs such as `width`, `height`, or image objects; see `demo/src/main-demo.m`.
- Script code usually draws through `$('cgContext')`, then reaches back into `$('CGContext')` for Objective-C state such as frame counters, mouse location, or font registration; see `demo/rounded-rectangles.js`.
- Mixed mode is normal here: the demos combine canvas-style `ctx.*` methods with `cg*` globals from `src/mulle-js-cgcontext.m`.
- Prefer the current bridge code and demos over older generic prose. `asset/dox/TOC.md` is useful background, but the live source of truth is the `cgContext`/`CGContext` bridge in `src/MulleJS+MulleUI.m`.

## Verify/report

- When you touch the bridge, check both sides: one Objective-C host file and one JS demo file.
- Report which family changed: canvas surface, MulleUI bridge, or math/layout helper. The repo keeps those concerns separate even though they all land in `MulleJS`.
