<!-- keywords: cgContext, CGContext, CALayerLog, loadImage, clearRect, measureText -->
# mulle-graphics-js

Use this topic when user code embeds a MulleGraphicsJS script and you need to prove whether the Objective-C host seeded the bridge correctly. This repo adds no library-specific `MULLE_*TRACE` switches or extra verifier craft flags; the useful local hooks are the demo hosts, bridge stderr, and a few bridged native methods.

## Understand first

```bash
mulle-sde howto show debugger mulle-graphics-js
mulle-sde howto show coder mulle-graphics-js
mulle-sde code search cgContext
mulle-sde code search loadImage
mulle-sde code search CALayerLog
```

## Main local checks

| Symptom | Inspect | Start with |
| --- | --- | --- |
| Nothing draws or canvas size is wrong | Host seeding of `cgContext`, `CGContext`, `width`, and `height` before `runScriptFileUTF8String:` | `src/MulleJS+MulleUI.h`, `src/MulleJS+MulleUI.m`, `demo/src/main-demo.m` |
| Image or pattern becomes `undefined` | `loadImage()` stderr plus repeat-flag matching in `createPattern()` | `src/MulleJS+MulleUI.m`, `src/mulle-js-cgcontext.m` |
| Text metrics or erasing differ from browser canvas | Known partial bridge behavior around `measureText()` and `clearRect()` | `src/mulle-js-cgcontext.m` |
| Mouse or frame-driven animation looks wrong | The bridged native `CGContext` object, not the canvas API alone | `demo/src/main-rounded-rectangles.m`, `demo/rounded-rectangles.js` |

## Local references

- `README.md`
- `src/MulleJS+MulleUI.h`
- `src/MulleJS+MulleUI.m`
- `src/MulleJS+Canvas.m`
- `src/mulle-js-cgcontext.m`
- `demo/src/main-demo.m`
- `demo/src/main-rounded-rectangles.m`
- `demo/demo.js`
- `demo/rounded-rectangles.js`

## Local workflow

- Reproduce in the matching demo host first. `demo/src/main-demo.m` is the reference shape for seeding both context keys plus `width` and `height`. `demo/src/main-rounded-rectangles.m` is the better host for frame, mouse, and script-switching problems.
- Use the same host-side logging hook as the rounded-rectangles demo: it imports `MulleCA/CALayer+DebugPrivate.h` and calls `CALayerLog( "%#@", context)` before running the script.
- For script-visible diagnostics, copy the pattern from `demo/rounded-rectangles.js`: read `[context numberOfFrames]` and `[context mouseLocation]`, then draw the values back into the surface with `cgText(...)`.
- Watch stderr for bridge-owned failures. `loadImage()` prints explicit errors when the stored object is not `CGBitmapDrawable` or when texture creation fails for the current `CGContext`.
- Use shared mulle-sde verifier guidance for `-DDEBUG` or sanitizers. This repo does not add its own verifier-only environment variables.

## Verify/report

- Name the failing bridge family: host seeding, canvas bridge, native-object bridge, or math/layout helper.
- Include the exact key or call that failed: `cgContext`, `CGContext`, `$`, `loadImage`, `createPattern`, `measureText`, `clearRect`, `[context mouseLocation]`, or `[context numberOfFrames]`.
- Call out the known local limitations instead of treating them as user mistakes: `clearRect()` is marked `needs fixing`, `measureText()` currently returns only `width`, image patterns require matching repeat flags and power-of-two textures, and `textBaseline`, shadow properties, `putImageData`, `strokeText`, and `toDataURL` are TODO or absent.
- `getImageData()` is available and returns straight RGBA bytes, so a test can assert on the rendered pixels instead of only on `print` output. `undefined` means the backend has no framebuffer readback or the rect is outside the canvas; treat that as inconclusive, not as black.
