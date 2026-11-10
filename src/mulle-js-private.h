//
//  mulle-js-private.h
//  MulleGraphicsJS
//
//  Copyright (c) 2021 Nat! - Mulle kybernetiK.
//  All rights reserved.
//
//
//  Redistribution and use in source and binary forms, with or without
//  modification, are permitted provided that the following conditions are met:
//
//  Redistributions of source code must retain the above copyright notice, this
//  list of conditions and the following disclaimer.
//
//  Redistributions in binary form must reproduce the above copyright notice,
//  this list of conditions and the following disclaimer in the documentation
//  and/or other materials provided with the distribution.
//
//  Neither the name of Mulle kybernetiK nor the names of its contributors
//  may be used to endorse or promote products derived from this software
//  without specific prior written permission.
//
//  THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
//  AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
//  IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
//  ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE
//  LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
//  CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
//  SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
//  INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
//  CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
//  ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
//  POSSIBILITY OF SUCH DAMAGE.
//
#ifndef mulle_js_private_h__
#define mulle_js_private_h__

#include "include.h"

#include <mquickjs.h>
#include <MulleJS/mulle_js_stdlib_ids-private.h>

//
// What this library has to say that the engine does not.
//
// mquickjs hands a C function its `this` and its arguments as values; there is
// no stack to push and pop, so a "function" is any C function with the
// JSCFunction shape and the work is reading arguments out of `argv`. The
// helpers below are that reading, the wrapping of host values in JavaScript
// objects, and the registration of globals.
//
// Two engine facts shape the wrapping:
//
//   - A user class is declared by the *standard library*, and MulleJS's library
//     declares exactly two: "id" for Objective-C objects and "void *" for host
//     pointers. So nothing here can add a class, and host values are wrapped in
//     the "void *" class -- the same one MulleJS's marshalling uses for a bare
//     pointer argument, which is why every object this library makes carries a
//     tag (see below). The payload is the engine's opaque pointer.
//
//   - There is no interceptor. The mujs bridge read and wrote the canvas
//     properties (fillStyle, lineWidth, ...) through userdata getters and
//     setters; mquickjs has no such hook, because a class's properties are also
//     declared in the standard library. The canvas therefore gets its
//     properties from JavaScript instead, as accessors installed with
//     Object.defineProperty() (see mulle_js_define_accessor()).
//


//
// The kind of host object, kept in a property of every object this library
// creates.
//
// A tagged object of the "void *" class is indistinguishable from a bare
// pointer the Objective-C bridge wrapped, so the tag is what says "this is
// mine, and it is a context/paint/color/image". It is a property rather than a
// user value slot because a foreign object of that class has no user value
// slots at all, and reading past the end of them is read as an engine bug.
//
enum mulle_js_canvas_tag
{
   MULLE_JS_CANVAS_TAG_CONTEXT = 1,
   MULLE_JS_CANVAS_TAG_PAINT,
   MULLE_JS_CANVAS_TAG_COLOR,
   MULLE_JS_CANVAS_TAG_IMAGE,
   MULLE_JS_CANVAS_TAG_POINT,
   MULLE_JS_CANVAS_TAG_PATH
};

#define MULLE_JS_CANVAS_TAG_KEY      "mulle_canvasTag"
#define MULLE_JS_CANVAS_GLOBAL_KEY   "mulle_canvas"


#define CGCONTEXT_TAG   "cgContext"
#define CGPAINT_TAG     "cgPaint"
#define CGCOLOR_TAG     "cgColor"
#define CGPOINT_TAG     "CGPoint"


struct mulle_js_function_table
{
   char         *name;
   JSCFunction  *f;
   char          n_args;
   char          is_global;
};


#define mulle_js_define( x, n)         { #x, x, n, 0 }
#define mulle_js_define_global( x, n)  { #x, x, n, 1 }


//
// Reading arguments
//
// Index 0 is the first argument. A missing argument reads as undefined, which
// the number and boolean readers turn into 0; use mulle_js_has_argument() when
// the difference matters (an optional argument that must not be defaulted).
//
MULLE_GRAPHICS_JS_GLOBAL
int    mulle_js_has_argument( int argc, int i);

MULLE_GRAPHICS_JS_GLOBAL
double   mulle_js_number_argument( JSContext *ctx, int argc, JSValue *argv, int i);

MULLE_GRAPHICS_JS_GLOBAL
int      mulle_js_int_argument( JSContext *ctx, int argc, JSValue *argv, int i);

MULLE_GRAPHICS_JS_GLOBAL
int      mulle_js_boolean_argument( JSContext *ctx, int argc, JSValue *argv, int i);

//
// The argument as a C string, copied out of the JavaScript heap: mquickjs
// gives five bytes of scratch and points into a string the GC may move, so a
// copy is the only way to hold on to one across an allocation. The copy
// belongs to the caller and is freed with mulle_free(). Returns NULL if the
// argument is not a string -- JS_ToCString() would print "undefined" for one,
// which is not what "no argument was given" means here.
//
MULLE_GRAPHICS_JS_GLOBAL
char   *mulle_js_copy_argument( JSContext *ctx, int argc, JSValue *argv, int i);


//
// Host objects
//
MULLE_GRAPHICS_JS_GLOBAL
JSValue   mulle_js_new_tagged_object( JSContext *ctx, int tag);

MULLE_GRAPHICS_JS_GLOBAL
int   mulle_js_tag_of_object( JSContext *ctx, JSValue value);

MULLE_GRAPHICS_JS_GLOBAL
void   mulle_js_set_number_property( JSContext *ctx,
                                      JSValue object,
                                      char *key,
                                      double value);

MULLE_GRAPHICS_JS_GLOBAL
double   mulle_js_number_property( JSContext *ctx, JSValue object, char *key);

MULLE_GRAPHICS_JS_GLOBAL
JSValue   mulle_js_get_property( JSContext *ctx, JSValue object, char *key);


//
// The prototype of the objects of one tag, made on first use.
//
// Objects of the "void *" class all share the class prototype the standard
// library built, which must stay what it is: the Objective-C bridge wraps its
// pointers in that class too. Each tag therefore gets a prototype of its own,
// created empty and hung off one global object, and every object this library
// makes is pointed at it with Object.setPrototypeOf().
//
MULLE_GRAPHICS_JS_GLOBAL
JSValue   mulle_js_prototype_for_tag( JSContext *ctx, int tag);

//
// Give a host object its kind's methods. "table" is terminated by a NULL name
// and the property is named after the part of the entry's name following the
// last underscore, so "CGContext_function_fillRect" becomes "fillRect".
//
MULLE_GRAPHICS_JS_GLOBAL
void   mulle_js_define_functions( JSContext *ctx,
                                  JSValue object,
                                  struct mulle_js_function_table *table);

//
// ... but with the full name, for the cg* globals.
//
MULLE_GRAPHICS_JS_GLOBAL
void   mulle_js_define_global_functions( JSContext *ctx,
                                         struct mulle_js_function_table *table);

//
// Install a property accessor, the stand-in for the userdata interceptor
// mquickjs does not have. The getter is called with the object as `this`, the
// setter with the object as `this` and the assigned value as its only
// argument. Either may be NULL.
//
MULLE_GRAPHICS_JS_GLOBAL
void   mulle_js_define_accessor( JSContext *ctx,
                                 JSValue object,
                                 char *key,
                                 JSCFunction *getter,
                                 JSCFunction *setter);

MULLE_GRAPHICS_JS_GLOBAL
void   mulle_js_define_global_function( JSContext *ctx,
                                        JSCFunction *func,
                                        char *name,
                                        int n_args);

MULLE_GRAPHICS_JS_GLOBAL
void   mulle_js_define_global_number( JSContext *ctx, double value, char *name);

//
// Call a JavaScript function, which is how the canvas gets its prototype and
// its accessors (Object.setPrototypeOf, Object.defineProperty): the engine has
// no C API for either, and both are already in the library it carries.
//
MULLE_GRAPHICS_JS_GLOBAL
JSValue   mulle_js_call2( JSContext *ctx,
                          JSValue function,
                          JSValue this_object,
                          JSValue argument1,
                          JSValue argument2);

MULLE_GRAPHICS_JS_GLOBAL
JSValue   mulle_js_call3( JSContext *ctx,
                          JSValue function,
                          JSValue this_object,
                          JSValue argument1,
                          JSValue argument2,
                          JSValue argument3);

//
// The global of `name`, as a value, or JS_UNDEFINED if there is none.
//
MULLE_GRAPHICS_JS_GLOBAL
JSValue   mulle_js_lookup_global( JSContext *ctx, char *name);

//
// Throw a TypeError the way the engine's own builtins do, so a script sees an
// ordinary JavaScript error instead of a C return it cannot inspect.
//
MULLE_GRAPHICS_JS_GLOBAL
JSValue   mulle_js_type_error( JSContext *ctx, char *format, ...);


#endif
