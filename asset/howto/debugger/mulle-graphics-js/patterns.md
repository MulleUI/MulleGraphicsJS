<!-- keywords: debugger, MulleGraphicsJS, cgContext, CGContext, loadImage, createPattern, mouseLocation -->
# Patterns

Debug by following the same split the repo uses: host seeding first, then JS bridge setup, then per-call canvas code.

## Start at the host `drawInContext:` method

```objective-c
js = [MulleJS instance];
[js setObject:context
       forKey:@"CGContext"];
[js setObject:[NSValue valueWithPointer:context]
       forKey:@"cgContext"];
[js setObject:@(canvas.size.width)
       forKey:@"width"];
[js setObject:@(canvas.size.height)
       forKey:@"height"];
[js runScriptFileUTF8String:"demo.js"];
```

- `demo/src/main-demo.m` is the full reference shape: preload fonts, seed both context keys, seed size, then run the script.
- `demo/src/main-rounded-rectangles.m` is the better repro host for mouse/frame bugs because it enables `UIWindowStyleInputPolling` and forwards the script path from `argv[1]`.

## Trace missing globals through the category chain

```objective-c
@implementation MulleJS ( Canvas)
MULLE_OBJC_DEPENDS_ON_CATEGORY( MulleJS, MulleUI);
- (void) includeJavaScript
{
   mulle_js_init_javascript_math( self->_state);
   mulle_js_init_cgcontext_canvas( self->_state);
}
```

- If `ctx.arc`, `ctx.fillRect`, or `Math.PI` is missing, start in `src/MulleJS+Canvas.m`.
- If `$`, `loadImage`, `cgDegToRad`, or `CGColorMakeWithUTF8String` is missing, jump to `src/MulleJS+MulleUI.m`, which calls `mulle_js_init_cgcontext_global`.
- If C-style globals such as `sin` or `M_PI` are missing, the owning code is `src/MulleJS+Math.m` and `src/mulle-js-math.c`.

## Debug image and pattern failures as a pair

```javascript
var image = loadImage("checker", "repeat");
var pattern = ctx.createPattern(image, "repeat");
ctx.fillStyle = pattern;
```

- `loadImage` in `src/MulleJS+MulleUI.m` looks up a native object by key and requires it to conform to `CGBitmapDrawable`.
- `createPattern` in `src/mulle-js-cgcontext.m` only accepts images created by `loadImage()` with the same repetition flags.
- When the fill becomes `undefined`, debug both calls together, not in isolation.

## Treat native state bugs as bridged-object bugs

```javascript
var ctx = $('cgContext');
var context = $('CGContext');
var frame = [context numberOfFrames] / 8;
var point = [context mouseLocation];
[context useFontWithNameUTF8String:"symbols2"]
```

- `demo/rounded-rectangles.js` is the reference for mixed JS plus Objective-C message syntax.
- Frame counters, mouse position, and font activation come from the bridged native object, not from browser events or DOM-like canvas state.

## Split math bugs from geometry bugs

```javascript
var angle = cgDegToRad(45);
ctx.rotate(angle + sin([$('CGContext') numberOfFrames] / 10.0));
```

- `Math.*` comes from `mulle_js_init_javascript_math` in `src/MulleJS+Canvas.m`.
- C globals such as `sin`, `cos`, and `M_PI` come from `src/mulle-js-math.c`.
- `cgDegToRad` and `cgRadToDeg` are exported from `src/mulle-js-cgcontext.m`, not from the math category.
- If a point-like value behaves oddly, inspect `src/mulle-js-layout.c`; this repo only installs a very small `CGPoint` bridge.
