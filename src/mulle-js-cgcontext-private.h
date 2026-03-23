//
// Copyright (c) 2020 Nat!, Mulle kybernetiK
//
#ifndef mulle_js_cgcontext_private_h__
#define mulle_js_cgcontext_private_h__

/*
 * Images are passed to cgFunctions inside this wrapper. The flags are
 * used for repetition.
 */
struct mulle_js_cgimage
{
   int      handle;
   float    width;
   float    height;
   int      flags;
};

#define MULLE_JS_CGIMAGE_TAG   "cgImage"


void   mulle_js_push_CGContext( js_State *J, void *pointer, float w, float h);
void   mulle_js_push_CGImage( js_State *J, int handle, float w, float h, int flags);
#include <mulle-color/CGColor.h>
void   mulle_js_push_CGColor( js_State *J, CGColor color);

// ugliness...
int   mulle_js_parse_repetition( char *s, int flags);

#endif
