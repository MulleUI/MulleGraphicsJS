//
//  mulle-js-layout.c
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
#define _GNU_SOURCE

#include "mulle-js-private.h"
#include "mulle-js-layout.h"
#include "mulle-js-layout-private.h"

#include "include-private.h"

#include <math.h>


/*
 * CGPoint
 *
 * A point is a host object of the canvas's "void *" class with its two
 * components as properties. It used to be malloc'd userdata with a finalizer,
 * which the engine no longer offers a hook for -- and it does not need to: two
 * numbers in an object are collected with the object.
 */
JSValue   mulle_js_push_CGPoint( JSContext *ctx, CGPoint point)
{
   JSGCRef   object_ref;
   JSValue   object;

   JS_AddGCRef( ctx, &object_ref);

   object_ref.val = mulle_js_new_tagged_object( ctx, MULLE_JS_CANVAS_TAG_POINT);
   if( ! JS_IsException( object_ref.val))
   {
      mulle_js_set_number_property( ctx, object_ref.val, "x", point.x);
      mulle_js_set_number_property( ctx, object_ref.val, "y", point.y);
   }

   object = object_ref.val;
   JS_DeleteGCRef( ctx, &object_ref);
   return( object);
}


void  mulle_js_init_layout( JSContext *ctx)
{
   // the point prototype exists so that the first point does not have to make
   // it, and so that a script can hang something off it
   mulle_js_prototype_for_tag( ctx, MULLE_JS_CANVAS_TAG_POINT);
}
