<!-- keywords: MulleGraphicsJS, quirks, cgContext, CGContext, createPattern, measureText -->
# Quirks

## The context keys are exact

- Current code and demos use `cgContext` for the raw drawing userdata and `CGContext` for the bridged Objective-C object; see `src/MulleJS+MulleUI.h`, `src/MulleJS+MulleUI.m`, `demo/src/main-demo.m`, and `demo/rounded-rectangles.js`.
- Do not copy `nvgContext` from older prose in `asset/dox/TOC.md`. The live bridge code special-cases `cgContext`, not `nvgContext`.

## The canvas surface is only a partial HTML5 clone

- `src/mulle-js-cgcontext.m` marks several browser-style APIs as missing or partial: `strokeText`, `toDataURL`, `textBaseline`, and shadow properties are TODO or absent.
- `putImageData()` is available and is the inverse of `getImageData()`: same `{ width, height, data }` shape, device pixels only, and it ignores the transform, `globalAlpha` and the composite operation, replacing the destination alpha instead of blending. It keeps one scratch texture per size and updates it in place, because uploading a frame per call is already the expensive part.
- `measureText()` currently builds an object with only `width`.
- `getImageData()` is available: it reads the framebuffer through `-readFramebufferBitmap:framebufferBitmapType:allocator:` and returns `{ width, height, data }` with straight, unpremultiplied, top-down RGBA bytes. A backend without framebuffer readback returns `undefined`, not a black image.
- `clearRect()` is explicitly marked `needs fixing`, so do not assume browser-identical behavior without checking the C bridge.

## Fonts and patterns need native cooperation

- Font names are not magically available. `demo/src/main-demo.m` calls `[context fontWithNameUTF8String:"sans"]`, and `demo/rounded-rectangles.js` uses `[context useFontWithNameUTF8String:"symbols2"]` before drawing with that face.
- Pattern creation is strict in `src/mulle-js-cgcontext.m`: `createPattern()` returns `undefined` unless the image came from `loadImage()` with matching repetition flags.
- The same file notes that repeating images must be power-of-two.

## Bridged values are not DOM objects

- `$()` auto-converts numeric `NSValue` and `NSNumber` payloads to JS numbers, but other native objects stay bridged userdata or Objective-C objects; see `src/MulleJS+MulleUI.m`.
- `demo/rounded-rectangles.js` treats `[context mouseLocation]` as an indexable x/y pair, not a browser event object.
- `src/mulle-js-layout.c` only installs a minimal `CGPoint` bridge. Do not expect rich point helpers or DOM-style geometry objects.

## Mixed MulleJS syntax is normal here

- JS files in this repo use both JavaScript calls (`ctx.fillRect(...)`) and MulleJS Objective-C message syntax (`[context numberOfFrames]`) in the same script.
- Do not rewrite that style into browser-only idioms when following the existing demos.
