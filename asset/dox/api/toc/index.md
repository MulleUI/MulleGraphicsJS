# MulleGraphicsJS Library Documentation for AI
<!-- Keywords: JavaScript, Canvas, Graphics, Math, MulleJS, Layout, mulle-objc -->

## 1. Introduction & Purpose

MulleGraphicsJS adds JavaScript support for HTML5-canvas-like drawing on the
MulleGraphics platform. It is the bridge layer between the MulleJS JavaScript
interpreter and the MulleGraphics rendering stack: it supplies the C helper
functions that canvas categories are written with, an extended `Math` object,
and a `CGPoint` host type.

- **Problem it solves:** It lets Objective-C applications drive drawing from
  JavaScript. A host object (a canvas context, a paint, a color, an image, a
  point, a path) is wrapped as a JavaScript object with methods and properties,
  and a script can call `ctx.fillRect(...)`, `Math.PI`, etc.
- **Key features:** an extended `Math` object and optional C-style global math
  functions, a deterministic `Math.random` seed, a `CGPoint` host type, and the
  generic machinery for building tagged host objects, prototypes, method
  tables, property accessors, and global registrations.
- **Relationship to other libraries:** It depends on **MulleJS** (the
  mquickjs-based JavaScript runtime and Objective-C/JavaScript bridge) and on
  **MulleGraphics** (CGContext, CGColor, CGPoint and the rendering backend).
  Concrete canvas categories (`MulleJS+...` categories that install context,
  paint, image and path methods) build on the helpers declared here.

The library is a small foundation: the public C API is a handful of init and
seed functions, plus the private-but-installed helper surface that canvas
categories use. There is no test directory in this project; the `demo/`
directory contains the working usage examples.

## 2. Key Concepts & Design Philosophy

**MulleJS category chain.** Functionality is added to the `MulleJS` class
through categories. Every category in this library implements
`- (void) includeJavaScript`, so each one overrides the one before it. A
category that overrides another must declare it with
`MULLE_OBJC_DEPENDS_ON_CATEGORY( MulleJS, <Other>)`; otherwise mulle-objc
considers the load order unspecified and aborts with "Not all classes have
been loaded by the runtime". In this library `MulleJS( Math)` declares
`MULLE_OBJC_DEPENDS_ON_CATEGORY( MulleJS, Layout)`, which puts `Layout` at the
base of the chain.

**mquickjs values, not a stack.** The engine hands a C function its `this` and
its arguments as values; there is no stack to push and pop. A "function" is any
C function with the `JSCFunction` shape, and its work is reading arguments out
of the `argv` array. The helpers in `mulle-js-private.h` are exactly that
reading, plus the wrapping of host values and the registration of globals.

**Host objects are tagged "void *" objects.** The engine's standard library
declares only two user classes: `id` (Objective-C objects) and `void *` (host
pointers). This library can therefore not add a class, and wraps every host
value in the `void *` class. Because such an object is indistinguishable from a
bare pointer the Objective-C bridge wrapped, every object this library creates
carries a numeric tag in the property `mulle_canvasTag` (`MULLE_JS_CANVAS_TAG_KEY`).
The tag says what the object is: `context`, `paint`, `color`, `image`, `point`
or `path` (see `enum mulle_js_canvas_tag`).

**Per-tag prototypes.** Objects of the `void *` class all share the class
prototype the standard library built, which must stay as it is (the
Objective-C bridge wraps its pointers in that class too). Each tag therefore
gets a prototype of its own, created empty on first use and hung off a single
global object named `mulle_canvas` (`MULLE_JS_CANVAS_GLOBAL_KEY`). Every object
this library makes is pointed at its prototype with `Object.setPrototypeOf()`.
That global is also the marker that says "this context already has a canvas".

**No interceptor.** mquickjs has no userdata getter/setter hook, so canvas
properties (`fillStyle`, `lineWidth`, ...) are installed from JavaScript with
`Object.defineProperty()` via `mulle_js_define_accessor()`. The descriptor is
`configurable`, so a second installation replaces the first and init is
idempotent.

**Math fills gaps.** The engine's standard library already has a `Math` object,
but not all of it. `mulle_js_init_javascript_math()` adds the missing
functions (`hypot`, `cbrt`, the inverse hyperbolics, `log1p`, `expm1`, ...) to
whatever `Math` is present and creates `Math` only if no standard library made
it.

**Deterministic random.** `Math.random` runs an xorshift64* generator of its
own instead of `rand()`, so a seed can be pinned and the sequence is identical
on every platform. The generator state is process-global, not per-context. If
it is never seeded, the first `Math.random` call seeds it from the wall clock
mixed with an address, so two unseeded runs differ.

## 3. Core API & Data Structures

All signatures below are copied verbatim from the headers. `MULLE_GRAPHICS_JS_GLOBAL`
is the library's export macro (from `src/generic/include.h`); `JSContext`,
`JSValue` and `JSCFunction` come from `mquickjs.h`.

### 3.1. `mulle-js-math.h`

Public C entry points that populate a JavaScript context with math support.

#### `void mulle_js_init_javascript_math( JSContext *ctx)`

Adds the `Math` package (`Math.cos`, `Math.PI`, ...) to the context. It fills
the gaps in whatever `Math` the engine's standard library already provided and
creates a `Math` object only if none exists, so the unit does not depend on
which standard library MulleJS was built with.

Functions installed: `abs`, `acos`, `acosh`, `asin`, `asinh`, `atan`, `atan2`,
`atanh`, `cbrt`, `ceil`, `clz32`, `cos`, `cosh`, `exp`, `expm1`, `floor`,
`fround`, `hypot`, `imul`, `log`, `log10`, `log1p`, `log2`, `max`, `min`,
`pow`, `random`, `round`, `sign`, `sin`, `sinh`, `sqrt`, `tan`, `tanh`,
`trunc`.

Constants installed: `Math.E`, `Math.LN10`, `Math.LN2`, `Math.LOG10E`,
`Math.PI`, `Math.SQRT1_2`, `Math.SQRT_2`.

#### `void mulle_js_init_c_math( JSContext *ctx)`

Adds C global functions and constants to the context: the global functions are
the same table as above but with their plain names (no `Math.` prefix), for
entries whose `is_global` flag is set, and the constants `M_E`, `M_LN10`,
`M_LN2`, `M_LOG10E`, `M_PI`, `M_SQRT1_2`, `M_SQRT_2` are installed as globals.

#### `void mulle_js_set_random_seed( unsigned long long seed)`

Seeds `Math.random`. The same seed gives the same sequence on every platform,
which is what a reproducible demo needs. A `0` seed is replaced internally by a
fixed non-zero constant (xorshift can never leave 0), so `0` is a seed like any
other. One sequence per process, not per context. Never seeding is not an
error: the first `Math.random` call then seeds from the clock, so two runs
differ.

### 3.2. `mulle-js-layout.h`

#### `void mulle_js_init_layout( JSContext *ctx)`

Initializes the `CGPoint` host type by creating the `point` prototype (tag
`MULLE_JS_CANVAS_TAG_POINT`) so that the first point does not have to make it,
and so that a script can hang something off it.

### 3.3. `MulleJS+Math.h`

```objc
@interface MulleJS( Math)

+ (void) setRandomSeed:(unsigned long long) seed;

@end
```

- **Purpose:** Adds the `Math` object to a `MulleJS` interpreter and exposes
  the random seed as a class method.
- **Lifecycle / integration:** The category implements
  `- (void) includeJavaScript`, which calls `mulle_js_init_c_math( self->_state)`.
  The category declares `MULLE_OBJC_DEPENDS_ON_CATEGORY( MulleJS, Layout)` so
  that `Layout` sits below it in the chain.
- **`+ (void) setRandomSeed:(unsigned long long) seed`:** Forwards to
  `mulle_js_set_random_seed()`. Seed once at startup, before any script runs.
  Not seeding is not an error.

### 3.4. `MulleJS+Layout.h`

```objc
@interface MulleJS( Layout)
@end
```

- **Purpose:** Adds layout types (currently `CGPoint`) to a `MulleJS`
  interpreter.
- **Lifecycle / integration:** The category implements
  `- (void) includeJavaScript`, which calls `mulle_js_init_layout( self->_state)`.
  It is the base of the category chain in this library (see `MulleJS( Math)`).

### 3.5. `MulleObjCDeps+MulleGraphicsJS.h`

```objc
@interface MulleObjCDeps( MulleGraphicsJS)

+ (struct _mulle_objc_dependency *) dependencies;

@end
```

- **Purpose:** Declares this library's load dependencies so the mulle-objc
  loader links it correctly. This header is required to be public so that other
  libraries depending on this one can declare their load in their
  `MulleObjCLoader` class.
- **Guard:** The whole interface is wrapped in `#ifdef __MULLE_OBJC__`.
- **`+ (struct _mulle_objc_dependency *) dependencies`:** Returns the static
  dependency array (generated into `objc-deps.inc` during the build, terminated
  by `{ MULLE_OBJC_NO_CLASSID, MULLE_OBJC_NO_CATEGORYID }`).

### 3.6. `MulleGraphicsJS.h`

The umbrella header. It imports `import.h`, defines the version macro and pulls
in the exported public headers.

```c
#define MULLE_GRAPHICS_JS_VERSION  ((0UL << 20) | (0 << 8) | 3)
```

### 3.7. `mulle-js-private.h` (internal, installed as a private header)

The engine glue: reading arguments, wrapping host values, registering
functions and globals, calling into JavaScript. Canvas categories are written
with these; ordinary users of the library do not need them.

#### `enum mulle_js_canvas_tag`

```c
enum mulle_js_canvas_tag
{
   MULLE_JS_CANVAS_TAG_CONTEXT = 1,
   MULLE_JS_CANVAS_TAG_PAINT,
   MULLE_JS_CANVAS_TAG_COLOR,
   MULLE_JS_CANVAS_TAG_IMAGE,
   MULLE_JS_CANVAS_TAG_POINT,
   MULLE_JS_CANVAS_TAG_PATH
};
```

The kind of host object, kept in the `mulle_canvasTag` property of every object
this library creates.

#### `struct mulle_js_function_table`

```c
struct mulle_js_function_table
{
   char         *name;
   JSCFunction  *f;
   char          n_args;
   char          is_global;
};
```

A table entry is named `prefix_something`, and the installed property is
`something` (the part after the last underscore). Helper macros:

```c
#define mulle_js_define( x, n)         { #x, x, n, 0 }
#define mulle_js_define_global( x, n)  { #x, x, n, 1 }
```

#### Reading arguments

Index 0 is the first argument. A missing argument reads as `undefined`, which
the number and boolean readers turn into `0`; use `mulle_js_has_argument()`
when the difference matters.

- `int mulle_js_has_argument( int argc, int i);` — whether index `i` is within `argc`.
- `double mulle_js_number_argument( JSContext *ctx, int argc, JSValue *argv, int i);` — argument as a `double`, `NAN` if missing or not convertible.
- `int mulle_js_int_argument( JSContext *ctx, int argc, JSValue *argv, int i);` — argument as an `int`, clamped to `INT_MIN`/`INT_MAX`, `0` if not a number.
- `int mulle_js_boolean_argument( JSContext *ctx, int argc, JSValue *argv, int i);` — argument as a truth value (the engine has no `ToBoolean` in its C API; `true`/`false` convert to 1/0).
- `char *mulle_js_copy_argument( JSContext *ctx, int argc, JSValue *argv, int i);` — the argument as a C string, copied out of the JavaScript heap. The copy belongs to the caller and is freed with `mulle_free()`. Returns `NULL` if the argument is not a string.

#### Host objects

- `JSValue mulle_js_new_tagged_object( JSContext *ctx, int tag);` — make a new object of the `void *` class, tag it, and give it the tag's prototype.
- `int mulle_js_tag_of_object( JSContext *ctx, JSValue value);` — the tag of an object, or `0` if it is not one of ours.
- `void mulle_js_set_number_property( JSContext *ctx, JSValue object, char *key, double value);` — set a numeric property.
- `double mulle_js_number_property( JSContext *ctx, JSValue object, char *key);` — read a numeric property (`0.0` if absent/null/not a number).
- `JSValue mulle_js_get_property( JSContext *ctx, JSValue object, char *key);` — read a property as a value.

#### Prototypes and registration

- `JSValue mulle_js_prototype_for_tag( JSContext *ctx, int tag);` — the prototype of one tag, created on first use and hung off the `mulle_canvas` global.
- `void mulle_js_define_functions( JSContext *ctx, JSValue object, struct mulle_js_function_table *table);` — install a NULL-terminated method table onto an object; property names are the part of each entry's name after the last underscore (`CGContext_function_fillRect` becomes `fillRect`).
- `void mulle_js_define_global_functions( JSContext *ctx, struct mulle_js_function_table *table);` — same, but with the full name, for the `cg*` globals.
- `void mulle_js_define_accessor( JSContext *ctx, JSValue object, char *key, JSCFunction *getter, JSCFunction *setter);` — install a property accessor (the stand-in for the userdata interceptor). Either accessor may be `NULL`; `configurable` is set so re-installation replaces.
- `void mulle_js_define_global_function( JSContext *ctx, JSCFunction *func, char *name, int n_args);` — install a single global function.
- `void mulle_js_define_global_number( JSContext *ctx, double value, char *name);` — install a single global number.

#### Calling into JavaScript

- `JSValue mulle_js_call2( JSContext *ctx, JSValue function, JSValue this_object, JSValue argument1, JSValue argument2);` — call a JavaScript function with two arguments.
- `JSValue mulle_js_call3( JSContext *ctx, JSValue function, JSValue this_object, JSValue argument1, JSValue argument2, JSValue argument3);` — call with three arguments.
- `JSValue mulle_js_lookup_global( JSContext *ctx, char *name);` — the global of `name` as a value, or `JS_UNDEFINED`.
- `JSValue mulle_js_type_error( JSContext *ctx, char *format, ...);` — throw a `TypeError` the way the engine's own builtins do, so a script sees an ordinary JavaScript error.

### 3.8. `mulle-js-layout-private.h` (internal)

- `JSValue mulle_js_push_CGPoint( JSContext *ctx, CGPoint point);` — make a tagged `point` object (`void *` class) with `x` and `y` properties from a `CGPoint`.
- `int mulle_js_parse_repetition( char *s, int flags);` — declared here for historical reasons; no implementation ships in this project. Do not rely on it.

## 4. Performance Characteristics

- **Registration:** `mulle_js_init_*` and `mulle_js_define_*` run once per
  context (or per install) and are O(n) in the size of the function table.
  `mulle_js_prototype_for_tag()` and the `mulle_canvas` global are created on
  first use and reused, so repeated initialization is cheap and idempotent.
- **Argument reading:** O(1) per argument. `mulle_js_copy_argument()` copies
  the string out of the JavaScript heap; the copy is O(n) in the string length.
- **Math functions:** O(1) each; they are direct calls into libm.
- **`Math.random`:** O(1) per call (xorshift64*). The generator is
  process-global.
- **Memory:** Host objects are ordinary JavaScript objects and are reclaimed by
  the engine's garbage collector; there is no explicit destroy step.
- **Thread safety:** Not thread-safe. A `JSContext` and the process-global
  random state must not be touched from more than one thread without external
  locking. All JavaScript execution and drawing calls are expected on the same
  (main/UI) thread.

## 5. AI Usage Recommendations & Patterns

**Best practices**
- Use the provided lifecycle: let the `MulleJS` category's `-includeJavaScript`
  run the `mulle_js_init_*` functions; do not call them twice expecting a
  different result (init is idempotent).
- Seed once at startup with `[MulleJS setRandomSeed:...]` when you need a
  reproducible demo. Pick any value; `0` is legal.
- When adding a category that overrides `-includeJavaScript`, always declare
  `MULLE_OBJC_DEPENDS_ON_CATEGORY( MulleJS, <EarlierCategory>)`.
- Build host objects with `mulle_js_new_tagged_object()` and identify them with
  `mulle_js_tag_of_object()`, never by guessing at the class.
- Free the result of `mulle_js_copy_argument()` with `mulle_free()`.

**Common pitfalls**
- Do not add a user class or an interceptor: the engine allows neither. Use the
  `void *` class plus a tag, and install properties with
  `mulle_js_define_accessor()`.
- Do not expect the `void *` class prototype to be per-tag; it is shared with
  the Objective-C bridge. Per-tag prototypes live off `mulle_canvas`.
- A missing argument is `undefined`, not absent; decide explicitly whether that
  means `0` (`mulle_js_number_argument`) or "no argument"
  (`mulle_js_has_argument`).
- Do not rely on `mulle_js_parse_repetition()`; it has no implementation here.
- The random sequence is process-global, not per-context: two contexts share
  it.

**Idiomatic usage**
- Put every `mulle_js_init_*` behind a category's `-includeJavaScript`, and put
  the category declarations in the `MulleJS+*.h` public headers, each guarded
  by `__has_include( "MulleJS.h")` before `#import "MulleJS.h"`.
- Give a host object its methods by defining a
  `struct mulle_js_function_table` with `mulle_js_define(...)` entries, then
  call `mulle_js_define_functions()` on the tag's prototype.
- Read arguments through the `mulle_js_*_argument()` helpers rather than
  touching `JS_ToNumber` directly.

## 6. Integration Examples

### Example 1: Seeding the random generator from Objective-C

```objc
#import "import.h"
#import <MulleGraphicsJS/MulleGraphicsJS.h>

// Call once at startup, before any script runs, to make Math.random repeatable.
// The sequence is the same on every platform, so a recorded run can be replayed.
[MulleJS setRandomSeed:0];
```

### Example 2: Adding Math to a MulleJS category

```objc
// MulleJS+Math.m
#import "MulleJS+Math.h"

#import "import-private.h"

#include "mulle-js-math.h"


@implementation MulleJS( Math)

// The category chain: Layout is the base, Math adds to what it installed.
MULLE_OBJC_DEPENDS_ON_CATEGORY( MulleJS, Layout);

- (void) includeJavaScript
{
   mulle_js_init_c_math( self->_state);
}

@end
```

### Example 3: Declaring a host object's method table (C)

```c
#include "mulle-js-private.h"

// The property name is the part after the last underscore: "fillRect".
static JSValue   CGContext_function_fillRect( JSContext *ctx,
                                              JSValue *this_val,
                                              int argc,
                                              JSValue *argv)
{
   double   x;
   double   y;
   double   w;
   double   h;

   x = mulle_js_number_argument( ctx, argc, argv, 0);
   y = mulle_js_number_argument( ctx, argc, argv, 1);
   w = mulle_js_number_argument( ctx, argc, argv, 2);
   h = mulle_js_number_argument( ctx, argc, argv, 3);

   // ... draw ...
   return( JS_UNDEFINED);
}


static struct mulle_js_function_table   CGContext_function_table[] =
{
   mulle_js_define( CGContext_function_fillRect, 4),
   { NULL, 0 }
};


void   mulle_js_init_my_canvas( JSContext *ctx)
{
   JSValue   proto;

   // The tag's prototype, made on first use and shared by every context.
   proto = mulle_js_prototype_for_tag( ctx, MULLE_JS_CANVAS_TAG_CONTEXT);
   if( ! JS_IsException( proto))
      mulle_js_define_functions( ctx, proto, CGContext_function_table);
}
```

### Example 4: Wrapping a C value as a tagged host object

```c
#include "mulle-js-private.h"

// A CGPoint becomes an object of the "void *" class, tagged "point", with x/y.
JSValue   mulle_js_push_CGPoint( JSContext *ctx, CGPoint point)
{
   JSValue   object;

   object = mulle_js_new_tagged_object( ctx, MULLE_JS_CANVAS_TAG_POINT);
   if( ! JS_IsException( object))
   {
      mulle_js_set_number_property( ctx, object, "x", point.x);
      mulle_js_set_number_property( ctx, object, "y", point.y);
   }
   return( object);
}
```

### Example 5: Installing a property accessor instead of an interceptor

```c
#include "mulle-js-private.h"

static JSValue   CGContext_get_lineWidth( JSContext *ctx,
                                          JSValue *this_val,
                                          int argc,
                                          JSValue *argv)
{
   // this_val points at the host object; read its stored width.
   return( JS_NewFloat64( ctx, mulle_js_number_property( ctx, *this_val,
                                                         "lineWidth")));
}


void   mulle_js_install_lineWidth( JSContext *ctx, JSValue context)
{
   mulle_js_define_accessor( ctx, context, "lineWidth",
                             CGContext_get_lineWidth, NULL);
}
```

## 7. Dependencies

Direct `mulle-sde` library dependencies (from
`.mulle/etc/sourcetree/config`):

- **MulleGraphics** — the rendering stack this library draws onto: `CGContext`,
  `CGColor`, `CGPoint` and the drawing backend.
- **MulleJS** — the mquickjs-based JavaScript runtime and Objective-C/JavaScript
  bridge; supplies `JSContext`, `JSValue`, the `MulleJS` class and its
  `_state`, and the standard-library class ids used by `mulle-js-private.h`.
- **mulle-objc-tools** — build-time dependency (`no-header`, `no-link`) used by
  the Objective-C loader generation; no API is used directly.

MulleGraphicsJS sits above MulleGraphics and MulleJS, providing the JavaScript
glue and canvas helper layer that concrete canvas categories build upon.
