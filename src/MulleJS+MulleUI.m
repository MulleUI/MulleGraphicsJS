//
//  MulleJS+MulleUI.m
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

#import "MulleJS+MulleUI.h"

#import "import-private.h"

#include "mulle-js-private.h"
#include "mulle-js-math.h"
#include "mulle-js-cgcontext.h"
#include "mulle-js-cgcontext-private.h"
#include <math.h>


@implementation MulleJS ( MulleUI)

//
// we want "image name" and repetition optionally
//
static void   MulleJS_loadImage(js_State *J)
{
   char                    *s;
   NSString                *key;
   MulleJS                 *self;
   id <CGBitmapDrawable>   image;
   CGContext               *context;
   char                    *repetition;
   NSUInteger              textureFlags;
   CGSize                  size;
   CGImage                 *cgImage;

   js_getregistry( J, "MulleJS");
   self = js_touserdata(J, -1, MULLEJS_TAG);
   js_pop( J, 1);

   // grab the UIImage from objectForKey:
   s     = (char *) js_tostring(J, 1);
   key   = @( s);
   image = [self objectForKey:key];
   if( ! [image conformsToProtocol:@protocol( CGBitmapDrawable)])
   {
      fprintf( stderr, "Could not retrieve \"%s\" as bitmap image\n", s);
      js_pushundefined( J);
      return;
   }

   repetition = "";
   if( js_isdefined( J, 2))
      repetition = (char *) js_tostring(J, 2);
   textureFlags = mulle_js_parse_repetition( repetition, 0);
   context    = [self objectForKey:@"CGContext"];

   cgImage = [image cgImageWithContext:context
                          textureFlags:textureFlags];
   if( cgImage == nil)
   {
      fprintf( stderr, "Could not make a texture out of \"%s\" with flags %ld\n",
                        s, (long) textureFlags);
      js_pushundefined( J);
      return;
   }

   // TODO: why do we need to push textureFlags here ?
   size = [image size];
   mulle_js_push_CGImage( J,
                           (int) [cgImage textureID],
                           size.width,
                           size.height,
                           (int) [cgImage textureFlags]);
}


- (void) uiPushValue:(id) value
              forKey:(NSString *) key
{
   struct js_State *J = _state;

   // special JS for properties
   if( [key isEqualToString:@"cgContext"])
   {
      mulle_js_push_CGContext( J,
                                [value pointerValue],
                                [[self objectForKey:@"width"] doubleValue],
                                [[self objectForKey:@"height"] doubleValue]);
      return;
   }

   if( [key isEqualToString:@"background"])
   {
      CGColor   color;

      [value getBytes:&color];

      // value is a NSValue of CGColor
      mulle_js_push_CGColor( J, color);
      js_setglobal( J, "background");
   }

   // push as generic 'id' object
   js_getglobal( J, "Object");
   js_getproperty( J, -1, "prototype");
   js_newuserdata( J, MULLE_JS_ID_USERDATA_TAG, value, 0);
}


static void   MulleJS_objectForKey(js_State *J)
{
   char       *s;
   NSString   *key;
   char       *type;
   id         value;
   MulleJS    *self;

   js_getregistry( J, "MulleJS");
   self = js_touserdata(J, -1, MULLEJS_TAG);

   s     = (char *) js_tostring(J, 1);
   key   = @( s);
   value = [self objectForKey:key];
   if( ! value)
   {
      js_pushundefined( J);
      return;
   }

   if( [value isKindOfClass:[NSValue class]])
   {
      type  = [value objCType];
      switch( *type)
      {
      case _C_SEL       :
      case _C_CHR       :
      case _C_BOOL      :
      case _C_UCHR      :
      case _C_SHT       :
      case _C_USHT      :
      case _C_INT       :
      case _C_UINT      :
      case _C_LNG       :
      case _C_ULNG      :
      case _C_LNG_LNG   :
      case _C_ULNG_LNG  :
      case _C_FLT       :
      case _C_DBL       :
#ifdef _C_LNG_DBL
      case _C_LNG_DBL   :
#endif
         js_pushnumber( J, [value doubleValue]);
         return;
      }
   }

   [self uiPushValue:value
              forKey:key];
}


// @property( assign) NSUInteger  value;
// @property( retain) id          other;
MULLE_OBJC_DEPENDS_ON_CATEGORY( MulleJS, Math);

// - (id) method:(id) other;
- (void) includeJavaScript
{
   js_State  *J = _state;

   js_newcfunction( J, MulleJS_loadImage, "loadImage", 1);
   js_setglobal( J, "loadImage");

   js_newcfunction(J, MulleJS_objectForKey, "$", 1);
   js_setglobal(J, "$");

   mulle_js_init_cgcontext_global( self->_state);
}

@end

