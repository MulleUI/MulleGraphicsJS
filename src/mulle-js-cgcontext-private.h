//
//  mulle-js-cgcontext-private.h
//  MulleGraphicsJS
//
//  Copyright (c) 2026 Nat! - Mulle kybernetiK.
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
#ifndef mulle_js_cgcontext_private_h__
#define mulle_js_cgcontext_private_h__

#include "include.h"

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


MULLE_GRAPHICS_JS_GLOBAL
void   mulle_js_push_CGContext( js_State *J, void *pointer, float w, float h);
MULLE_GRAPHICS_JS_GLOBAL
void   mulle_js_push_CGImage( js_State *J, int handle, float w, float h, int flags);
#include <mulle-color/CGColor.h>
MULLE_GRAPHICS_JS_GLOBAL
void   mulle_js_push_CGColor( js_State *J, CGColor color);

// ugliness...
MULLE_GRAPHICS_JS_GLOBAL
int   mulle_js_parse_repetition( char *s, int flags);

#endif
