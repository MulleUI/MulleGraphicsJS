<!-- keywords: debugger, MulleGraphicsJS, MulleJS, cgContext, CGContext, loadImage, measureText -->
# mulle-graphics-js

Use this topic when a MulleGraphicsJS script draws the wrong thing, cannot see native state, or behaves differently from browser canvas. In this repo most failures land in the `MulleJS(Canvas)` bridge, the `MulleJS(MulleUI)` object/image bridge, or the small math/layout helpers installed around them.

## Understand first

```bash
mulle-sde howto show coder mulle-graphics-js
mulle-sde api list
mulle-sde code search includeJavaScript
mulle-sde code search cgContext
mulle-sde code search loadImage
mulle-sde code search measureText
```

## Main local families

| If this breaks | Inspect | Start with |
| --- | --- | --- |
| JS has no drawing surface, wrong canvas size, or missing `Math` methods | `MulleJS(Canvas)` plus host-side seeding of `cgContext`, `CGContext`, `width`, `height` | `src/MulleJS+Canvas.m`, `demo/src/main-demo.m` |
| `$()`, `loadImage`, fonts, or native state look wrong | `MulleJS(MulleUI)` and the hardcoded bridge keys | `src/MulleJS+MulleUI.h`, `src/MulleJS+MulleUI.m`, `demo/src/main-rounded-rectangles.m`, `demo/rounded-rectangles.js` |
| A canvas call is partial or browser-incompatible | the C bridge in `src/mulle-js-cgcontext.m` | `src/mulle-js-cgcontext.m`, `demo/demo.js` |
| Angles, globals, or point-like values behave unexpectedly | `MulleJS(Math)` and `MulleJS(Layout)` | `src/MulleJS+Math.m`, `src/mulle-js-math.c`, `src/mulle-js-layout.c` |

## Local references

- `README.md`
- `src/MulleJS+Canvas.m`
- `src/MulleJS+MulleUI.h`
- `src/MulleJS+MulleUI.m`
- `src/mulle-js-cgcontext.m`
- `src/mulle-js-math.c`
- `src/mulle-js-layout.c`
- `demo/src/main-demo.m`
- `demo/src/main-rounded-rectangles.m`
- `demo/demo.js`
- `demo/rounded-rectangles.js`

## Local workflow

- Reproduce against the demo host that matches the symptom: `demo/src/main-demo.m` for plain canvas setup, `demo/src/main-rounded-rectangles.m` for frame counters, mouse state, fonts, and script swapping.
- First diff what native code injects before `runScriptFileUTF8String:`. In this repo many apparent JS bugs are really missing `cgContext`/`CGContext`, missing `width`/`height`, or missing preloaded font/image objects.
- Then map the failure to the owning bridge: `src/MulleJS+Canvas.m` installs JS `Math` and canvas methods, `src/MulleJS+MulleUI.m` installs `$`, `loadImage`, and the global `cg*` surface, and `src/mulle-js-cgcontext.m` implements the actual canvas behavior.
- There is no dedicated test suite here. The demos and bridge source are the executable truth.

## Verify/report

- Report the failing family by name: canvas bridge, native-object/image bridge, or math/layout helper.
- Include the exact key or call that failed (`cgContext`, `CGContext`, `$`, `loadImage`, `createPattern`, `measureText`, `clearRect`, `cgDegToRad`, ...).
- For image, font, or mouse issues, note which demo host you used and the concrete repetition string, font name, or native method involved.
