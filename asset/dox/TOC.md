# MulleGraphicsJS Library Documentation for AI
<!-- Keywords: JavaScript, Canvas, Graphics, NanoVG, MulleUI, Drawing, HTML5 -->

## 1. Introduction & Purpose

MulleGraphicsJS provides JavaScript support for HTML5-style canvas drawing on the MulleGraphics platform. It bridges JavaScript code (via MulleJS) with the NanoVG-based MulleGraphics rendering engine, enabling developers to write familiar HTML5 Canvas API code that executes natively on MulleUI applications. The library also extends JavaScript with standard Math functions and basic layout types (CGPoint).

This library is part of the MulleUI framework ecosystem and depends on both MulleGraphics (for rendering) and MulleJS (for JavaScript runtime integration). It enables scripting of graphics operations, animations, and UI elements using JavaScript within a Mulle Objective-C application.

Key features include HTML5 Canvas 2D API compatibility, extended NanoVG global functions for advanced graphics, Math object with standard JavaScript math functions and C math globals, image loading and pattern support, and integration with MulleUI's CGContext and graphics types.

## 2. Key Concepts & Design Philosophy

**JavaScript-Native Integration:** MulleGraphicsJS follows the "write once, run native" philosophy. JavaScript code using familiar Canvas API methods (like `ctx.fillRect()`, `ctx.arc()`) is directly mapped to NanoVG C functions through a C binding layer. This provides near-native performance with JavaScript's ease of use.

**Dual API Surface:** The library exposes two complementary APIs:
- **Canvas API** (`ctx.*` methods): HTML5-compatible methods on the context object for web developers
- **Global NanoVG API** (`nvg*` functions): Direct access to NanoVG functions for advanced users who need features beyond Canvas 2D

**Context as Data Bridge:** The special `$()` function retrieves Objective-C objects from the JavaScript environment. Common use: `var ctx = $('nvgContext')` retrieves the NanoVG context, and `var cgContext = $('CGContext')` retrieves the Core Graphics context for frame counting and mouse input.

**State Management:** Graphics state (transforms, colors, stroke/fill properties) is managed through save/restore operations matching both Canvas API (`ctx.save()`, `ctx.restore()`) and NanoVG conventions (`nvgSave()`, `nvgRestore()`).

**Image Handling:** Images are loaded via `loadImage(name, repetition)` which retrieves bitmap assets from the Objective-C environment and converts them to NanoVG textures. Repetition patterns control tiling behavior.

**Math Extensions:** Beyond graphics, the library provides a complete JavaScript `Math` object and optional C-style global math functions (`cos()`, `M_PI`) for computational convenience.

## 3. Core API & Data Structures

### 3.1. `mulle-js-nanovg.h` - Canvas/NanoVG JavaScript Bindings

This header defines the primary initialization functions that populate the JavaScript environment with canvas drawing capabilities.

#### `void mulle_js_init_nanovg_canvas(void *J)`
- **Purpose:** Initializes Canvas 2D API methods on context objects
- **Effect:** Creates JavaScript context object with methods like `beginPath()`, `arc()`, `fill()`, `stroke()`, etc.
- **Usage:** Called by MulleJS Canvas category to enable HTML5-compatible drawing

#### `void mulle_js_init_nanovg_global(void *J)`
- **Purpose:** Initializes global NanoVG functions in JavaScript
- **Effect:** Creates global functions like `nvgBeginPath()`, `nvgRect()`, `nvgFill()`, and NanoVG constants
- **Usage:** Called by MulleJS MulleUI category for direct NanoVG access

#### Canvas Context API (via `ctx.*`)

When a NanoVG context is pushed to JavaScript via `$('nvgContext')`, it becomes a JavaScript object with these methods:

**Path Construction:**
- `beginPath()` - Start a new path
- `closePath()` - Close the current path
- `moveTo(x, y)` - Move path cursor without drawing
- `lineTo(x, y)` - Draw line to point
- `arc(cx, cy, radius, startAngle, endAngle, anticlockwise)` - Draw circular arc
- `arcTo(x1, y1, x2, y2, radius)` - Draw arc between two tangent lines
- `bezierCurveTo(c1x, c1y, c2x, c2y, x, y)` - Draw cubic Bezier curve
- `quadraticCurveTo(cpx, cpy, x, y)` - Draw quadratic curve (maps to `nvgQuadTo`)

**Basic Shapes:**
- `fillRect(x, y, w, h)` - Draw filled rectangle
- `strokeRect(x, y, w, h)` - Draw rectangle outline
- `clearRect(x, y, w, h)` - Clear rectangle area
- `rect(x, y, w, h)` - Add rectangle to path
- `roundedRect(x, y, w, h, radius)` - Add rounded rectangle to path

**Rendering:**
- `fill()` - Fill the current path
- `stroke()` - Stroke the current path

**Transforms:**
- `save()` - Push current state to stack
- `restore()` - Pop state from stack
- `translate(x, y)` - Translate coordinate system
- `rotate(angle)` - Rotate coordinate system (radians)
- `scale(x, y)` - Scale coordinate system
- `transform(a, b, c, d, e, f)` - Apply transform matrix
- `setTransform(a, b, c, d, e, f)` - Replace transform with matrix

**Styling Properties:**
- `fillStyle` - Set fill color (string like "red" or "#FF0000") or paint object
- `strokeStyle` - Set stroke color (string) or paint object
- `globalAlpha` - Set global transparency (0.0-1.0)
- `lineWidth` - Set stroke width
- `lineCap` - Set line cap style ("butt", "round", "square")
- `lineJoin` - Set line join style ("miter", "round", "bevel")
- `miterLimit` - Set miter limit for sharp corners
- `font` - Set font (parsed format: "SIZEpx FONTNAME")
- `textAlign` - Set text alignment
- `textBaseline` - Set text baseline
- `globalCompositeOperation` - Set blend mode ("source-over", "destination-atop", etc.)

**Gradients & Patterns:**
- `createLinearGradient(x0, y0, x1, y1)` - Create linear gradient (returns gradient object)
- `createRadialGradient(x0, y0, r0, x1, y1, r1)` - Create radial gradient
- `createPattern(image, repetition)` - Create pattern from image ("repeat", "repeat-x", "repeat-y", "no-repeat")

**Text:**
- `fillText(text, x, y)` - Draw filled text
- `strokeText(text, x, y)` - Draw stroked text

**Images:**
- `drawImage(image, ...)` - Draw image (multiple overloads for position and clipping)

**Scissoring:**
- `scissor(x, y, w, h)` - Set scissor rectangle
- `intersectScissor(x, y, w, h)` - Intersect with existing scissor
- `resetScissor()` - Remove scissor clipping

#### Global NanoVG Functions (via `nvg*`)

These functions mirror NanoVG's C API and provide more direct control:

**State Management:**
- `nvgSave(ctx)` - Save graphics state
- `nvgRestore(ctx)` - Restore graphics state
- `nvgResetTransform(ctx)` - Reset transform to identity

**Path Functions:**
- `nvgBeginPath(ctx)` - Begin new path
- `nvgClosePath(ctx)` - Close path
- `nvgMoveTo(ctx, x, y)` - Move to position
- `nvgLineTo(ctx, x, y)` - Line to position
- `nvgQuadTo(ctx, cx, cy, x, y)` - Quadratic curve
- `nvgBezierTo(ctx, c1x, c1y, c2x, c2y, x, y)` - Cubic Bezier
- `nvgArc(ctx, cx, cy, r, a0, a1, dir)` - Arc (dir: NVG_CW or NVG_CCW)
- `nvgArcTo(ctx, x1, y1, x2, y2, radius)` - Arc to

**Shape Functions:**
- `nvgRect(ctx, x, y, w, h)` - Rectangle
- `nvgRoundedRect(ctx, x, y, w, h, r)` - Rounded rectangle
- `nvgRoundedRectVarying(ctx, x, y, w, h, radTL, radTR, radBR, radBL)` - Per-corner radii
- `nvgCircle(ctx, cx, cy, r)` - Circle
- `nvgEllipse(ctx, cx, cy, rx, ry)` - Ellipse

**Rendering:**
- `nvgFill(ctx)` - Fill path
- `nvgStroke(ctx)` - Stroke path

**Transforms:**
- `nvgTranslate(ctx, x, y)` - Translate
- `nvgRotate(ctx, angle)` - Rotate (radians)
- `nvgScale(ctx, x, y)` - Scale
- `nvgSkewX(ctx, angle)` - Skew X
- `nvgSkewY(ctx, angle)` - Skew Y
- `nvgTransform(ctx, a, b, c, d, e, f)` - Apply matrix

**Styling:**
- `nvgStrokeWidth(ctx, width)` - Set stroke width
- `nvgLineCap(ctx, cap)` - Set cap (NVG_BUTT, NVG_ROUND, NVG_SQUARE)
- `nvgLineJoin(ctx, join)` - Set join (NVG_MITER, NVG_ROUND, NVG_BEVEL)
- `nvgMiterLimit(ctx, limit)` - Set miter limit
- `nvgStrokeColor(ctx, color)` - Set stroke color (nvgColor object)
- `nvgFillColor(ctx, color)` - Set fill color (nvgColor object)
- `nvgStrokePaint(ctx, paint)` - Set stroke paint (nvgPaint object)
- `nvgFillPaint(ctx, paint)` - Set fill paint (nvgPaint object)
- `nvgGlobalAlpha(ctx, alpha)` - Set global alpha
- `nvgGlobalCompositeOperation(ctx, op)` - Set composite operation
- `nvgGlobalCompositeBlendFunc(ctx, sfactor, dfactor)` - Set blend function
- `nvgGlobalCompositeBlendFuncSeparate(ctx, srcRGB, dstRGB, srcAlpha, dstAlpha)` - Separate blend

**Text:**
- `nvgFontFace(ctx, name)` - Set font by name
- `nvgFontFaceId(ctx, id)` - Set font by ID
- `nvgFontSize(ctx, size)` - Set font size
- `nvgFontBlur(ctx, blur)` - Set font blur
- `nvgTextAlign(ctx, align)` - Set alignment (NVG_ALIGN_LEFT | NVG_ALIGN_TOP, etc.)
- `nvgTextLetterSpacing(ctx, spacing)` - Set letter spacing
- `nvgTextLineHeight(ctx, height)` - Set line height
- `nvgText(ctx, x, y, text, end)` - Draw text (end typically NULL)
- `nvgTextBox(ctx, x, y, breakWidth, text, end)` - Draw wrapped text
- `nvgTextColor(ctx, textColor, backgroundColor)` - Set text colors

**Scissoring:**
- `nvgScissor(ctx, x, y, w, h)` - Set scissor
- `nvgIntersectScissor(ctx, x, y, w, h)` - Intersect scissor
- `nvgResetScissor(ctx)` - Clear scissor

**Paints & Gradients:**
- `nvgLinearGradient(ctx, sx, sy, ex, ey, color1, color2)` - Create linear gradient
- `nvgRadialGradient(ctx, cx, cy, inr, outr, color1, color2)` - Create radial gradient
- `nvgBoxGradient(ctx, x, y, w, h, r, f, color1, color2)` - Create box gradient
- `nvgImagePattern(ctx, ox, oy, ex, ey, angle, image, alpha)` - Create image pattern

**Colors:**
- `nvgRGBf(r, g, b)` - Create RGB color (0.0-1.0)
- `nvgRGBAf(r, g, b, a)` - Create RGBA color (0.0-1.0)
- `nvgLerpRGBA(c1, c2, u)` - Interpolate colors
- `nvgHSL(h, s, l)` - Create HSL color
- `CGColorMakeWithUTF8String(colorString)` - Parse color from string ("red", "#FF0000", etc.)

**Utilities:**
- `nvgDegToRad(deg)` - Convert degrees to radians
- `nvgRadToDeg(rad)` - Convert radians to degrees
- `nvgBezierTessellation(ctx, tess)` - Set curve tessellation quality
- `nvgShapeAntiAlias(ctx, enabled)` - Enable/disable anti-aliasing
- `nvgPathWinding(ctx, dir)` - Set path winding (NVG_SOLID or NVG_HOLE)

**Constants:** NVG_CCW, NVG_CW, NVG_SOLID, NVG_HOLE, NVG_BUTT, NVG_ROUND, NVG_SQUARE, NVG_BEVEL, NVG_MITER, NVG_ALIGN_LEFT, NVG_ALIGN_CENTER, NVG_ALIGN_RIGHT, NVG_ALIGN_TOP, NVG_ALIGN_MIDDLE, NVG_ALIGN_BOTTOM, NVG_ALIGN_BASELINE, NVG_SOURCE_OVER, NVG_SOURCE_IN, NVG_SOURCE_OUT, NVG_ATOP, NVG_DESTINATION_OVER, NVG_DESTINATION_IN, NVG_DESTINATION_OUT, NVG_DESTINATION_ATOP, NVG_LIGHTER, NVG_COPY, NVG_XOR (and blend factor constants).

### 3.2. `mulle-js-math.h` - JavaScript Math Extensions

#### `void mulle_js_init_javascript_math(void *J)`
- **Purpose:** Creates JavaScript `Math` object with standard functions and constants
- **Functions:** `Math.abs()`, `Math.acos()`, `Math.asin()`, `Math.atan()`, `Math.atan2()`, `Math.ceil()`, `Math.cos()`, `Math.exp()`, `Math.floor()`, `Math.log()`, `Math.max()`, `Math.min()`, `Math.pow()`, `Math.random()`, `Math.round()`, `Math.sin()`, `Math.sqrt()`, `Math.tan()`, and many more (acosh, asinh, atanh, cbrt, cosh, sinh, tanh, trunc, expm1, log1p, log2, log10, hypot, fround, sign, clz32, imul)
- **Constants:** `Math.E`, `Math.LN10`, `Math.LN2`, `Math.LOG10E`, `Math.PI`, `Math.SQRT1_2`, `Math.SQRT_2`
- **Usage:** Call this to enable standard JavaScript math in the environment

#### `void mulle_js_init_c_math(void *J)`
- **Purpose:** Adds C-style global math functions and constants
- **Functions:** Global functions like `cos()`, `sin()`, `sqrt()`, etc. (without `Math.` prefix)
- **Constants:** `M_E`, `M_LN10`, `M_LN2`, `M_LOG10E`, `M_PI`, `M_SQRT1_2`, `M_SQRT_2`
- **Usage:** Optional for C-like math syntax in JavaScript

### 3.3. `mulle-js-layout.h` - Layout Types

#### `void mulle_js_init_layout(void *J)`
- **Purpose:** Initializes CGPoint JavaScript type
- **Effect:** Creates constructor and prototype for CGPoint objects
- **Usage:** Called automatically; enables point objects in JavaScript

#### `void mulle_js_push_CGPoint(js_State *J, CGPoint point)`
- **Purpose:** Push a CGPoint from C into JavaScript
- **Usage:** Internal function used when passing points from Objective-C to JavaScript

### 3.4. `MulleJS+Canvas.h` - Canvas Category

#### `@interface MulleJS(Canvas)`
- **Purpose:** Category that adds Canvas API initialization to MulleJS
- **Method:** `- (void) includeJavaScript` - Initializes Math and Canvas APIs
- **Dependencies:** Depends on MulleJS(MulleUI) category
- **Usage:** Automatically loaded when MulleGraphicsJS is linked

### 3.5. `MulleJS+Math.h` - Math Category

#### `@interface MulleJS(Math)`
- **Purpose:** Category that adds Math object to MulleJS (implicitly loaded via Canvas)
- **Usage:** Provides JavaScript Math support

### 3.6. `MulleJS+Layout.h` - Layout Category

#### `@interface MulleJS(Layout)`
- **Purpose:** Category that adds layout types to MulleJS
- **Usage:** Provides CGPoint support in JavaScript

### 3.7. `MulleJS+MulleUI.h` - MulleUI Integration Category

#### `@interface MulleJS(MulleUI)`
- **Purpose:** Bridges MulleUI objects with JavaScript environment
- **Key Method:** `- (void) uiPushValue:(id)value forKey:(NSString *)key`
  - Pushes Objective-C values into JavaScript with special handling
  - Special keys: `nvgContext` (NanoVG context), `CGContext` (graphics context), `background` (background color)
  - Generic objects pushed as userdata

**Global JavaScript Functions:**
- `$(key)` - Retrieve Objective-C object by key (equivalent to `[mulleJS objectForKey:@"key"]`)
- `loadImage(name, repetition)` - Load an image by host key or by file path
  - `name`: String key for the image asset
  - `repetition`: Optional string ("repeat", "repeat-x", "repeat-y", "no-repeat")
  - Returns: Image object usable with `createPattern()`

### 3.8. `MulleObjCLoader+MulleGraphicsJS.h` - Library Loading

#### `@interface MulleObjCLoader(MulleGraphicsJS)`
- **Purpose:** Declares library dependencies for proper load order
- **Method:** `+ (struct _mulle_objc_dependency *) dependencies`
- **Usage:** Ensures MulleGraphics and MulleJS load before MulleGraphicsJS

## 4. Performance Characteristics

**Drawing Operations:** Most drawing operations (paths, fills, strokes) have O(1) complexity from JavaScript's perspective, as they delegate directly to NanoVG C functions. The actual rendering cost depends on path complexity (number of vertices) and fill rules. NanoVG uses GPU acceleration when available, providing near-native performance.

**State Management:** Save/restore operations use a stack with O(1) push/pop. Deep nesting (many saves without restores) consumes memory linearly.

**Transform Operations:** Transforms are accumulated via matrix multiplication (O(1) per operation). Multiple transforms compound, so minimize chained transformations for best performance.

**Text Rendering:** Text operations involve font atlas lookup and glyph tessellation. Caching is handled by NanoVG, but first-time glyph rendering may be slower. Use `nvgTextBox` for wrapped text with O(n) complexity in text length.

**Image Patterns:** Image loading (`loadImage`) converts bitmaps to GPU textures once; subsequent pattern creation is O(1). Textures remain in GPU memory until released.

**JavaScript Overhead:** Function calls from JavaScript to C have minimal overhead (direct bindings via MuJS). Property setters (like `ctx.fillStyle = "red"`) parse strings and have slightly higher cost than direct function calls.

**Thread Safety:** Not thread-safe. All JavaScript execution and NanoVG calls must occur on the same thread (typically the main/UI thread).

**Memory Management:** JavaScript objects (colors, paints, images) use manual memory management via userdata with finalizers. Memory is freed when JavaScript garbage collects the objects.

## 5. AI Usage Recommendations & Patterns

**Best Practices:**
- Always use `$('nvgContext')` to retrieve the drawing context at the start of your script
- Pair `save()`/`restore()` or `nvgSave()`/`nvgRestore()` calls to maintain clean state
- Use Canvas API (`ctx.*`) for familiar HTML5 code; use NanoVG API (`nvg*`) for advanced features
- Cache the result of `$()` calls rather than calling repeatedly
- Prefer string color syntax (`"red"`, `"#FF0000"`) for simple cases; use color objects for gradients
- Use `Math.PI` for angle calculations, or `nvgDegToRad()` for degree-to-radian conversion
- Load images once with `loadImage()` and reuse the returned object

**Common Pitfalls:**
- Do not modify internal `_` prefixed fields (these are C implementation details)
- Remember that Canvas uses radians for angles, not degrees
- Gradient objects returned by `createLinearGradient()` etc. are not directly assignable to `fillStyle`; they must be used as paint objects
- The `$()` function returns `undefined` if the key doesn't exist; always check before use
- String color parsing is case-insensitive but limited to common color names and hex formats
- Images are loaded from a file path, or looked up by key when the host registered them
- Pattern repetition flags must match between `loadImage()` and `createPattern()`
- `NULL` in JavaScript (the global constant) is used for certain NanoVG function arguments (like `nvgText(..., NULL)`)

**Idiomatic Usage:**
- Retrieve context and inputs at the top: `var ctx = $('nvgContext'); var cgCtx = $('CGContext');`
- Use helper functions for repeated patterns (see demo files for examples)
- Combine transforms rather than resetting: `ctx.translate(); ctx.rotate(); ctx.scale();` then `ctx.save()` before, `ctx.restore()` after
- For animations, use `[cgContext numberOfFrames]` accessed via `$('CGContext')` to get frame count
- For interactivity, use `[cgContext mouseLocation]` which returns an array `[x, y]` in JavaScript
- Structure code with setup (colors, fonts) at top, save/restore blocks for isolated drawing, and cleanup (if needed) at bottom

**HTML5 Canvas Migration:**
- Most Canvas 2D API methods work identically to browser implementations
- Color strings are compatible (named colors, hex codes)
- Gradients work similarly but NanoVG gradients offer more control
- `getImageData( sx, sy, sw, sh)` returns `{ width, height, data }` with straight RGBA bytes read back from the framebuffer, so a script can assert on what it drew.
- `putImageData( img, dx, dy [, dirtyX, dirtyY, dirtyWidth, dirtyHeight])` writes such a block back. It ignores the transform, `globalAlpha` and the composite operation, replaces the destination pixels including their alpha, and leaves the fill style of the script alone.
- Both are built from generic MulleGraphics calls, so they work on any backend that can draw an image and read a framebuffer

## 6. Integration Examples

### Example 1: Basic Canvas Drawing - Shapes and Colors

```c
// Retrieve the NanoVG context from MulleUI
var ctx = $('nvgContext');

// Draw a filled rectangle with a simple color
ctx.fillStyle = "blue";
ctx.fillRect( 50, 50, 100, 100);

// Draw a stroked circle using path API
ctx.strokeStyle = "#FF6600";
ctx.lineWidth = 3;
ctx.beginPath();
ctx.arc( 200, 100, 40, 0, Math.PI * 2, false);
ctx.stroke();

// Draw a triangle with gradient fill
var gradient = ctx.createLinearGradient( 250, 50, 350, 150);
// Note: standard Canvas addColorStop not shown; use NVG colors instead
ctx.fillStyle = "red";
ctx.beginPath();
ctx.moveTo( 300, 50);
ctx.lineTo( 350, 150);
ctx.lineTo( 250, 150);
ctx.closePath();
ctx.fill();
```

### Example 2: Using Transform Stack for Rotation

```c
var ctx = $('nvgContext');

// Save state before transforms
ctx.save();

   // Move origin to center of rotation
   ctx.translate( 200, 200);
   ctx.rotate( Math.PI / 4);  // 45 degrees
   
   // Draw a square centered at origin
   ctx.fillStyle = "purple";
   ctx.fillRect( -25, -25, 50, 50);

// Restore to previous state
ctx.restore();

// This rectangle is not rotated
ctx.fillStyle = "green";
ctx.fillRect( 300, 200, 50, 50);
```

### Example 3: Text Rendering with Font Properties

```c
var ctx = $('nvgContext');

// Set font properties via string (size + name)
ctx.font = "24px sans";
ctx.fillStyle = "black";
ctx.fillText( "Hello, MulleGraphicsJS!", 50, 50);

// Or use NanoVG functions directly for more control
var vg = $('nvgContext');
nvgFontFace( vg, "sans");
nvgFontSize( vg, 18);
nvgTextColor( vg, 
              CGColorMakeWithUTF8String( 'darkblue'), 
              CGColorMakeWithUTF8String( 'white'));
nvgText( vg, 50, 100, "Direct NanoVG text", NULL);
```

### Example 4: Loading and Drawing Images with Patterns

```c
var ctx = $('nvgContext');

// Load an image that was registered in Objective-C
// with repeat tiling enabled
var img = loadImage( 'myTexture', 'repeat');

if( img)
{
   // Create a pattern from the image
   var pattern = ctx.createPattern( img, 'repeat');
   
   // Use pattern as fill style
   ctx.fillStyle = pattern;
   ctx.fillRect( 0, 0, 400, 300);
}
else
{
   console.log( "Image not found");
}
```

### Example 5: Animation with Frame Counter and Mouse Input

```c
var vg       = $('nvgContext');
var cgCtx    = $('CGContext');
var frame    = [cgCtx numberOfFrames];
var mouse    = [cgCtx mouseLocation];
var mouseX   = mouse[0];
var mouseY   = mouse[1];

// Animated rotation based on frame number
var angle = (frame * 0.05) % (Math.PI * 2);

// Draw rotating squares following mouse
for( var i = 0; i < 5; i++)
{
   nvgSave( vg);
   
      var scale = (5 - i) * 0.4;
      nvgTranslate( vg, mouseX, mouseY);
      nvgRotate( vg, angle + i * 0.5);
      nvgScale( vg, scale, scale);
      
      nvgBeginPath( vg);
      nvgRect( vg, -10, -10, 20, 20);
      nvgFillColor( vg, nvgRGBAf( i * 0.2, 0.5, 1.0 - i * 0.2, 0.8));
      nvgFill( vg);
   
   nvgRestore( vg);
}
```

### Example 6: NanoVG Global Functions - Rounded Rectangle with Gradient

```c
var vg = $('nvgContext');

// Create colors for gradient
var color1 = nvgRGBf( 1.0, 0.8, 0.0);  // Orange
var color2 = nvgRGBf( 1.0, 0.0, 0.5);  // Pink

// Create box gradient (soft rounded shadow effect)
var paint = nvgBoxGradient( vg, 100, 100, 200, 100, 
                            10, 20, color1, color2);

// Draw rounded rectangle with gradient
nvgBeginPath( vg);
nvgRoundedRect( vg, 100, 100, 200, 100, 10);
nvgFillPaint( vg, paint);
nvgFill( vg);

// Add a stroke
nvgStrokeColor( vg, CGColorMakeWithUTF8String( 'black'));
nvgStrokeWidth( vg, 2);
nvgStroke( vg);
```

### Example 7: Advanced Path with Bezier Curves

```c
var ctx = $('nvgContext');

ctx.strokeStyle = "#2E8B57";
ctx.lineWidth = 2;
ctx.beginPath();

// Start point
ctx.moveTo( 50, 150);

// Draw a smooth wave using Bezier curves
ctx.bezierCurveTo( 100, 50, 150, 250, 200, 150);
ctx.bezierCurveTo( 250, 50, 300, 250, 350, 150);

ctx.stroke();

// Draw control points for visualization
ctx.fillStyle = "red";
ctx.fillRect( 100 - 3, 50 - 3, 6, 6);
ctx.fillRect( 150 - 3, 250 - 3, 6, 6);
ctx.fillRect( 250 - 3, 50 - 3, 6, 6);
ctx.fillRect( 300 - 3, 250 - 3, 6, 6);
```

## 7. Dependencies

- **MulleGraphics** - Provides NanoVG rendering context, CGContext, colors, and bitmap support
- **MulleJS** - JavaScript runtime (MuJS-based) and Objective-C/JavaScript bridge
- **mulle-objc-list** - Internal dependency for build system (no direct API usage)

MulleGraphicsJS sits atop these libraries in the dependency hierarchy, providing the JavaScript API layer that makes MulleGraphics accessible from scripts.
