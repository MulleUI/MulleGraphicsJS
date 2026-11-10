<!-- keywords: debugger, MulleGraphicsJS, quirks, cgContext, CGContext, clearRect, measureText, createPattern -->
# Quirks

## The key names are hardcoded

- `src/MulleJS+MulleUI.h` documents the current special cases: `cgContext`, `CGContext`, and `background`.
- The `cgContext` path in `src/MulleJS+MulleUI.m` reads `width` and `height` back out of the `MulleJS` object when it builds the JS drawing surface. If those keys were never seeded, canvas geometry is wrong even though the raw pointer exists.
- Do not rename the demo keys while debugging. The bridge special-cases the literal strings.

## Category load order is part of the behavior

- `src/MulleJS+Canvas.m` declares `MULLE_OBJC_DEPENDS_ON_CATEGORY( MulleJS, MulleUI)`.
- `src/MulleJS+MulleUI.m` declares `MULLE_OBJC_DEPENDS_ON_CATEGORY( MulleJS, Math)`.
- Because of that chain, a missing `$`, `loadImage`, `cgDegToRad`, or C math global can show up as a canvas failure. Check initialization before blaming one specific canvas method.

## This is not a full HTML5 canvas clone

- `src/mulle-js-cgcontext.m` marks `clearRect()` as `needs fixing`.
- `measureText()` currently returns an object with only `width`.
- `strokeText`, `toDataURL`, `textBaseline`, and shadow properties are TODO or absent in the bridge tables.
- `putImageData()` exists: it writes an `{ width, height, data }` block back, ignoring the transform, `globalAlpha` and the composite operation. If pixels do not change, check the rect against the canvas, not the compositing.
- `getImageData()` exists and is the way to check what was really drawn: `{ width, height, data }` with straight RGBA bytes. If it returns `undefined`, the backend has no framebuffer readback (or the rect is outside the canvas), which is a different problem from a black image.
- Debug these as local bridge limitations first, not as script mistakes.

## Images, patterns, and fonts need native cooperation

- `loadImage()` returns `undefined` if the stored native object is not a `CGBitmapDrawable` or if texture creation fails in the current `CGContext`; see `src/MulleJS+MulleUI.m`.
- `createPattern()` returns `undefined` unless the image came from `loadImage()` with matching repetition flags; `src/mulle-js-cgcontext.m` also notes that repeating images must be power-of-two.
- Font availability is host-driven. `demo/src/main-demo.m` preloads `"sans"`, while `demo/rounded-rectangles.js` explicitly calls `[context useFontWithNameUTF8String:"symbols2"]`.

## Bridged values are not DOM objects

- `$()` only auto-converts numeric `NSValue` and `NSNumber` payloads to JS numbers in `src/MulleJS+MulleUI.m`; other values stay bridged objects or userdata.
- The demos intentionally mix `ctx.fillRect(...)` with Objective-C message syntax such as `[context mouseLocation]`. Do not "normalize" that away while debugging.
- `demo/rounded-rectangles.js` consumes mouse location as an indexable pair, while `src/mulle-js-layout.c` only installs a minimal `CGPoint` bridge. Do not assume rich browser-style geometry helpers exist.
