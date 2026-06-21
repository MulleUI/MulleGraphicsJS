<!-- keywords: MulleGraphicsJS, canvas, cgContext, CGContext, loadImage, cgRoundedRect -->
# Patterns

Use the repository demos' split: native code prepares the JS world, then the script draws.

## Seed the JS environment from `drawInContext:`

```objective-c
- (BOOL) drawInContext:(CGContext *) context
{
   CGRect    canvas;
   MulleJS   *js;

   if( ! [super drawInContext:context])
      return( NO);

   canvas = [self canvas];

   @autoreleasepool
   {
      js = [MulleJS instance];
      [js setObject:[NSValue valueWithPointer:context]
             forKey:@"cgContext"];
      [js setObject:context
             forKey:@"CGContext"];
      [js setObject:@( canvas.size.width)
             forKey:@"width"];
      [js setObject:@( canvas.size.height)
             forKey:@"height"];
      [js runScriptFileUTF8String:"demo.js"];
   }
   return( YES);
}
```

- This is the shape used by `demo/src/main-demo.m` and `demo/src/main-rounded-rectangles.m`.
- Preload fonts natively before the script if you want to select them by name in JS.

## Draw against `$('cgContext')` first

```javascript
var ctx = $('cgContext');

ctx.save();
ctx.translate(cx, cy);
ctx.scale(scale, scale);
ctx.rotate((Math.sin(i) / 10) * 7);

ctx.beginPath();
ctx.arc(0, 0, 12, 0, Math.PI * 2, true);
ctx.fillStyle = "orange";
ctx.fill();
ctx.restore();
```

- This is the normal happy path from `demo/demo.js` and `demo/rounded-rectangles.js`.
- `src/MulleJS+Canvas.m` initializes both the canvas surface and JavaScript `Math`, so `Math.PI` is available in canvas scripts.

## Use the bridged `CGContext` object for native state

```javascript
var ctx = $('cgContext');
var context = $('CGContext');
var frame = [context numberOfFrames] / 8;
var point = [context mouseLocation];
var cx = point[0];
var cy = point[1];
```

- Use this when you need frame counters, mouse state, or Objective-C methods from JS.
- This repository does not use browser events for demos; native state comes through the bridged object instead.

## Mix canvas methods with `cg*` globals when you need MulleGraphics-specific calls

```javascript
cgFontFace(ctx, "symbols2");
cgTextColor(ctx,
            CGColorMakeWithUTF8String("black"),
            CGColorMakeWithUTF8String("white"));
cgRoundedRect(ctx, -12.5, -12.5, 25, 25, 6);
cgFillColor(ctx, CGColorMakeWithUTF8String("purple"));
ctx.fill();
```

- `src/mulle-js-cgcontext.m` exports a large `cg*` global surface alongside the canvas object methods.
- The demos use this mixed style for text, rounded rectangles, colors, and gradients.

## Pair image loading with pattern creation

```javascript
var ctx = $('cgContext');
var image = loadImage("checker", "repeat");
var pattern = ctx.createPattern(image, "repeat");

ctx.fillStyle = pattern;
ctx.fillRect(0, 0, 128, 128);
```

- `loadImage` comes from `src/MulleJS+MulleUI.m`.
- Keep the repetition string the same on both calls; the bridge checks that pair.

## Lean on the built-in math helpers instead of hand-rolled constants

```javascript
var ctx = $('cgContext');
var frame = [$('CGContext') numberOfFrames];
var angle = cgDegToRad(45);
var wobble = sin(frame / 10.0);

ctx.rotate(angle + wobble);
```

- `src/MulleJS+Math.m` adds C-style globals such as `sin()` and `M_PI`.
- `src/MulleJS+Canvas.m` installs the regular JavaScript `Math` object, so both styles are local conventions here.
