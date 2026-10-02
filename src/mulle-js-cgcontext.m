//
//  mulle-js-cgcontext.m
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
#define _GNU_SOURCE

#include "mulle-js-private.h"
#include "mulle-js-cgcontext.h"
#include "mulle-js-cgcontext-private.h"

#include "include-private.h"

#import <MulleCG/CGContext+Drawing.h>
#import <MulleCG/CGContext+UIGraphicsDrawing.h>

#include <math.h>


#define CGCONTEXT_TAG   "cgContext"
#define CGPAINT_TAG     "cgPaint"
#define CGCOLOR_TAG     "cgColor"


// Local paint struct for gradient/pattern dispatch
enum
{
   MULLE_JS_PAINT_LINEAR_GRADIENT,
   MULLE_JS_PAINT_RADIAL_GRADIENT,
   MULLE_JS_PAINT_BOX_GRADIENT,
   MULLE_JS_PAINT_IMAGE_PATTERN
};

struct mulle_js_paint
{
   int       type;
   CGPoint   start;
   CGPoint   end;
   CGRect    rect;
   CGFloat   cornerRadius;
   CGFloat   feather;
   CGFloat   innerRadius;
   CGColor   innerColor;
   CGColor   outerColor;
   int       image;
   float     angle;
   float     alpha;
};


static void   mulle_js_paint_apply_fill( CGContext *ctx, struct mulle_js_paint *paint)
{
   switch( paint->type)
   {
   case MULLE_JS_PAINT_LINEAR_GRADIENT :
      CGContextSetFillLinearGradient( ctx, paint->start, paint->end, paint->innerColor, paint->outerColor);
      break;
   case MULLE_JS_PAINT_RADIAL_GRADIENT :
      CGContextSetFillRadialGradient( ctx,
         CACircleMakeWithCenterAndRadius( paint->start, paint->feather),
         paint->outerColor, paint->innerRadius, paint->innerColor);
      break;
   case MULLE_JS_PAINT_BOX_GRADIENT :
      CGContextSetFillBoxGradient( ctx, paint->rect, paint->cornerRadius,
         paint->innerColor, paint->feather, paint->outerColor);
      break;
   case MULLE_JS_PAINT_IMAGE_PATTERN :
      CGContextSetFillImagePattern( ctx, paint->image, paint->rect, paint->angle, paint->alpha);
      break;
   }
}


static void   mulle_js_paint_apply_stroke( CGContext *ctx, struct mulle_js_paint *paint)
{
   switch( paint->type)
   {
   case MULLE_JS_PAINT_LINEAR_GRADIENT :
      CGContextSetStrokeLinearGradient( ctx, paint->start, paint->end, paint->innerColor, paint->outerColor);
      break;
   case MULLE_JS_PAINT_RADIAL_GRADIENT :
      CGContextSetStrokeRadialGradient( ctx,
         CACircleMakeWithCenterAndRadius( paint->start, paint->feather),
         paint->outerColor, paint->innerRadius, paint->innerColor);
      break;
   case MULLE_JS_PAINT_BOX_GRADIENT :
      CGContextSetStrokeBoxGradient( ctx, paint->rect, paint->cornerRadius,
         paint->innerColor, paint->feather, paint->outerColor);
      break;
   case MULLE_JS_PAINT_IMAGE_PATTERN :
      CGContextSetStrokeImagePattern( ctx, paint->image, paint->rect, paint->angle, paint->alpha);
      break;
   }
}


static void   CGContext_function_generic( js_State *J,
                                           void (*f)( CGContext *))
{
   CGContext  *ctx;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   (*f)( ctx);

   js_pushundefined( J);
}


static void   CGContext_function_generic_int( js_State *J,
                                               void (*f)( CGContext *, int))
{
   CGContext  *ctx;
   int                 value;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   value = js_tointeger( J, 1 + offset);

   (*f)( ctx, value);

   js_pushundefined( J);
}


static void   CGContext_function_generic_int2( js_State *J,
                                               void (*f)( CGContext *, int, int))
{
   CGContext  *ctx;
   int                value1;
   int                value2;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   value1 = js_tointeger( J, 1 + offset);
   value2 = js_tointeger( J, 2 + offset);

   (*f)( ctx, value1, value2);

   js_pushundefined( J);
}


static void   CGContext_function_generic_int4( js_State *J,
                                               void (*f)( CGContext *, int, int, int, int))
{
   CGContext  *ctx;
   int                value1;
   int                value2;
   int                value3;
   int                value4;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   value1 = js_tointeger( J, 1 + offset);
   value2 = js_tointeger( J, 2 + offset);
   value3 = js_tointeger( J, 1 + offset);
   value4 = js_tointeger( J, 2 + offset);

   (*f)( ctx, value1, value2, value3, value4);

   js_pushundefined( J);
}


static void   CGContext_function_generic_float( js_State *J,
                                                 void (*f)( CGContext *, float))
{
   CGContext  *ctx;
   float              value;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   value = js_tonumber( J, 1 + offset);

   (*f)( ctx, value);

   js_pushundefined( J);
}


static void __attribute__ ((unused)) CGContext_function_generic_float2( js_State *J,
                                                  void (*f)( CGContext *, float, float))
{
   CGContext  *ctx;
   float              x;
   float              y;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   x = js_tonumber( J, 1 + offset);
   y = js_tonumber( J, 2 + offset);

   (*f)( ctx, x, y);

   js_pushundefined( J);
}


static void __attribute__ ((unused)) CGContext_function_generic_float3( js_State *J,
                                                  void (*f)( CGContext *, float, float, float))
{
   CGContext  *ctx;
   float              x;
   float              y;
   float              w;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   x = js_tonumber( J, 1 + offset);
   y = js_tonumber( J, 2 + offset);
   w = js_tonumber( J, 3 + offset);

   (*f)( ctx, x, y, w);

   js_pushundefined( J);
}


static void __attribute__ ((unused)) CGContext_function_generic_float4( js_State *J,
                                                 void (*f)( CGContext *, float, float, float, float))
{
   CGContext  *ctx;
   float              x;
   float              y;
   float              w;
   float              h;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   x = js_tonumber( J, 1 + offset);
   y = js_tonumber( J, 2 + offset);
   w = js_tonumber( J, 3 + offset);
   h = js_tonumber( J, 4 + offset);

   (*f)( ctx, x, y, w, h);

   js_pushundefined( J);
}


static void   CGContext_function_save(js_State *J)
{
   CGContext_function_generic( J, (void(*)(CGContext*)) CGContextSave);
}


/* only used globally */
static void   CGContext_function_resetTransform(js_State *J)
{
   CGContext_function_generic( J, (void(*)(CGContext*)) CGContextResetTransform);
}


/* only used by canvas */
static void   CGContext_function_setTransform(js_State *J)
{
   CGContext  *ctx;
   float              a, b, c, d, e, f;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   a = js_tonumber( J, 1 + offset);
   b = js_tonumber( J, 2 + offset);
   c = js_tonumber( J, 3 + offset);
   d = js_tonumber( J, 4 + offset);
   e = js_tonumber( J, 5 + offset);
   f = js_tonumber( J, 6 + offset);

   CGContextResetTransform( ctx);
   { CGAffineTransform xf = { a, b, c, d, e, f }; CGContextTransform( ctx, &xf); }

   js_pushundefined( J);
}


static void   CGContext_function_transform(js_State *J)
{
   CGContext  *ctx;
   float              a, b, c, d, e, f;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);


   a = js_tonumber( J, 1 + offset);
   b = js_tonumber( J, 2 + offset);
   c = js_tonumber( J, 3 + offset);
   d = js_tonumber( J, 4 + offset);
   e = js_tonumber( J, 5 + offset);
   f = js_tonumber( J, 6 + offset);

   { CGAffineTransform xf = { a, b, c, d, e, f }; CGContextTransform( ctx, &xf); }

   js_pushundefined( J);
}


static void   CGContext_function_arc(js_State *J)
{
   CGContext   *ctx;
   float       cx, cy, r, startAngle, endAngle;
   int         direction;
   int         offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   direction   = CARotationDirectionClockWise;

   cx          = js_tonumber( J, 1 + offset);
   cy          = js_tonumber( J, 2 + offset);
   r           = js_tonumber( J, 3 + offset);
   startAngle  = js_tonumber( J, 4 + offset);
   endAngle    = js_tonumber( J, 5 + offset);
   if( js_isdefined( J, 6 + offset))
      direction = js_toboolean( J, 6 + offset) ? CARotationDirectionCounterClockWise : CARotationDirectionClockWise;

   CGContextArcRadians( ctx, CACircleMakeWithCenterAndRadius( CGPointMake( cx, cy), r), startAngle, endAngle, direction);

   js_pushundefined( J);
}


static void   CGContext_function_arcTo(js_State *J)
{
   CGContext  *ctx;
   float              x1, y1, x2, y2, r;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   x1 = js_tonumber( J, 1 + offset);
   y1 = js_tonumber( J, 2 + offset);
   x2 = js_tonumber( J, 3 + offset);
   y2 = js_tonumber( J, 4 + offset);
   r  = js_tonumber( J, 5 + offset);

   CGContextArcTo( ctx, CGPointMake( x1, y1), CGPointMake( x2, y2), r);

   js_pushundefined( J);
}


static void   CGContext_function_bezierCurveTo(js_State *J)
{
   CGContext  *ctx;
   float              c1x, c1y, c2x, c2y, x, y;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   c1x = js_tonumber( J, 1 + offset);
   c1y = js_tonumber( J, 2 + offset);
   c2x = js_tonumber( J, 3 + offset);
   c2y = js_tonumber( J, 4 + offset);
   x   = js_tonumber( J, 5 + offset);
   y   = js_tonumber( J, 6 + offset);

   CGContextBezierTo( ctx, CGPointMake( c1x, c1y), CGPointMake( c2x, c2y), CGPointMake( x, y));

   js_pushundefined( J);
}


static void   CGContext_function_closePath(js_State *J)
{
   CGContext_function_generic( J, CGContextClosePath);
}


static void   CGPaint_free( js_State *J, void *data)
{
   mulle_free( data);
}


static void   CGPaint_create(js_State *J, struct mulle_js_paint *paint)
{
   struct mulle_js_paint     *pointer;

   pointer  = mulle_malloc( sizeof( struct mulle_js_paint));
   *pointer = *paint;

   js_getregistry( J, "cgPaint");
   js_getproperty( J, -1, "prototype");
   js_newuserdatax( J,
                   CGPAINT_TAG,
                   pointer,
                   0,
                   0,
                   0,
                   CGPaint_free);
}



static void   CGContext_function_createRadialGradient(js_State *J)
{
   struct mulle_js_paint   paint;
   float                   cx1, cy1, inr, outr;
   int                     offset;

   offset = 0;

   cx1   = js_tonumber( J, 1 + offset);
   cy1   = js_tonumber( J, 2 + offset);
   inr   = js_tonumber( J, 3 + offset);
//   cx2   = js_tonumber( J, 4 + offset);   // ignore
//   cy2   = js_tonumber( J, 5 + offset);  // ignore
   outr  = js_tonumber( J, 6 + offset);

   memset( &paint, 0, sizeof( paint));
   paint.type        = MULLE_JS_PAINT_RADIAL_GRADIENT;
   paint.start       = CGPointMake( cx1, cy1);
   paint.innerRadius = inr;
   paint.feather     = outr;
   paint.innerColor  = CGColorMakeWithHexColor( 0x000000FF);
   paint.outerColor  = CGColorMakeWithHexColor( 0xFFFFFFFF);

   CGPaint_create( J, &paint);
}



static void   CGContext_global_function_radialGradient(js_State *J)
{
   struct mulle_js_paint   paint;
   float                   cx1, cy1, inr, outr;
   CGColor                 *color1;
   CGColor                 *color2;
   int                     offset;

   offset = 1;

   cx1    = js_tonumber( J, 1 + offset);
   cy1    = js_tonumber( J, 2 + offset);
   inr    = js_tonumber( J, 3 + offset);
   outr   = js_tonumber( J, 4 + offset);
   color1 = js_touserdata( J, 5 + offset, CGCOLOR_TAG);
   color2 = js_touserdata( J, 6 + offset, CGCOLOR_TAG);

   if( ! color1 || ! color2)
   {
      js_pushundefined( J);
      return;
   }

   memset( &paint, 0, sizeof( paint));
   paint.type        = MULLE_JS_PAINT_RADIAL_GRADIENT;
   paint.start       = CGPointMake( cx1, cy1);
   paint.innerRadius = inr;
   paint.feather     = outr;
   paint.innerColor  = *color1;
   paint.outerColor  = *color2;

   CGPaint_create( J, &paint);
}



static void   CGContext_function_createLinearGradient(js_State *J)
{
   struct mulle_js_paint   paint;
   float                   sx, sy, ex, ey;
   int                     offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;

   sx = js_tonumber( J, 1 + offset);
   sy = js_tonumber( J, 2 + offset);
   ex = js_tonumber( J, 3 + offset);
   ey = js_tonumber( J, 4 + offset);

   memset( &paint, 0, sizeof( paint));
   paint.type       = MULLE_JS_PAINT_LINEAR_GRADIENT;
   paint.start      = CGPointMake( sx, sy);
   paint.end        = CGPointMake( ex, ey);
   paint.innerColor = CGColorMakeWithHexColor( 0x000000FF);
   paint.outerColor = CGColorMakeWithHexColor( 0xFFFFFFFF);

   CGPaint_create( J, &paint);
}



static void   CGContext_global_function_linearGradient(js_State *J)
{
   struct mulle_js_paint   paint;
   float                   sx, sy, ex, ey;
   CGColor                 *color1;
   CGColor                 *color2;
   int                     offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;

   sx     = js_tonumber( J, 1 + offset);
   sy     = js_tonumber( J, 2 + offset);
   ex     = js_tonumber( J, 3 + offset);
   ey     = js_tonumber( J, 4 + offset);
   color1 = js_touserdata( J, 5 + offset, CGCOLOR_TAG);
   color2 = js_touserdata( J, 6 + offset, CGCOLOR_TAG);

   if( ! color1 || ! color2)
   {
      js_pushundefined( J);
      return;
   }

   memset( &paint, 0, sizeof( paint));
   paint.type       = MULLE_JS_PAINT_LINEAR_GRADIENT;
   paint.start      = CGPointMake( sx, sy);
   paint.end        = CGPointMake( ex, ey);
   paint.innerColor = *color1;
   paint.outerColor = *color2;

   CGPaint_create( J, &paint);
}



static void   CGContext_global_function_boxGradient(js_State *J)
{
   struct mulle_js_paint   paint;
   float                   x, y, w, h, r, f;
   CGColor                 *color1;
   CGColor                 *color2;
   int                     offset;

   offset = 0;

   x      = js_tonumber( J, 1 + offset);
   y      = js_tonumber( J, 2 + offset);
   w      = js_tonumber( J, 3 + offset);
   h      = js_tonumber( J, 4 + offset);
   r      = js_tonumber( J, 5 + offset);
   f      = js_tonumber( J, 6 + offset);
   color1 = js_touserdata( J, 7 + offset, CGCOLOR_TAG);
   color2 = js_touserdata( J, 8 + offset, CGCOLOR_TAG);

   if( ! color1 || ! color2)
   {
      js_pushundefined( J);
      return;
   }

   memset( &paint, 0, sizeof( paint));
   paint.type         = MULLE_JS_PAINT_BOX_GRADIENT;
   paint.rect         = CGRectMake( x, y, w, h);
   paint.cornerRadius = r;
   paint.feather      = f;
   paint.innerColor   = *color1;
   paint.outerColor   = *color2;

   CGPaint_create( J, &paint);
}


int   mulle_js_parse_repetition( char *s, int flags)
{
   if( ! s)
      return( flags);

   switch( *s)
   {
   case 'r' :
      if( ! strncmp( "repeat", s, 6))
      {
         s = &s[ 6];
         if( ! strcmp( "-x", s))
            flags = CGImageFlagRepeatX;
         else
            if( ! strcmp( "-y", s))
               flags = CGImageFlagRepeatY;
            else
               flags = CGImageFlagRepeatX | CGImageFlagRepeatY;
      }
      break;

   case 'n' :
      if( ! strncmp( "no-repeat", s, 9))
         flags = 0;

   }
   return( flags);
}

//
// Images must be a power of two
//
static void   CGContext_function_createPattern(js_State *J)
{
   struct mulle_js_paint        *pointer;
   struct mulle_js_cgimage     *image;
   char                         *repetition;
   int                          flags;
   int                          offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;

   image      = js_touserdata( J, 1, MULLE_JS_CGIMAGE_TAG);
   repetition = (char *) js_tostring( J, 2 + offset);

   flags = mulle_js_parse_repetition( repetition, CGImageFlagRepeatX|CGImageFlagRepeatY);
   if( ! image || flags != image->flags)
   {
      // must have used loadImage with proper repeat!
      js_pushundefined( J);
      return;
   }

   pointer  = mulle_malloc( sizeof( struct mulle_js_paint));
   memset( pointer, 0, sizeof( *pointer));
   pointer->type  = MULLE_JS_PAINT_IMAGE_PATTERN;
   pointer->rect  = CGRectMake( 0, 0, image->width, image->height);
   pointer->image = image->handle;
   pointer->alpha = 1.0;

   js_getregistry( J, "cgPaint");
   js_getproperty( J, -1, "prototype");
   js_newuserdatax( J,
                   CGPAINT_TAG,
                   pointer,
                   0,
                   0,
                   0,
                   CGPaint_free);
}


static void   CGContext_function_imagePattern(js_State *J)
{
   struct mulle_js_paint      paint;
   float                      ox, oy, ex, ey, angle, alpha;
   struct mulle_js_cgimage   *image;
   int                        offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;

   ox    = js_tonumber( J, 1 + offset);
   oy    = js_tonumber( J, 2 + offset);
   ex    = js_tonumber( J, 3 + offset);
   ey    = js_tonumber( J, 4 + offset);
   angle = js_tonumber( J, 5 + offset);
   image = js_touserdata( J, 6 + offset, MULLE_JS_CGIMAGE_TAG);
   alpha = js_tonumber( J, 7 + offset);

   if( ! image)
   {
      js_pushundefined( J);
      return;
   }

   memset( &paint, 0, sizeof( paint));
   paint.type  = MULLE_JS_PAINT_IMAGE_PATTERN;
   paint.rect  = CGRectMake( ox, oy, ex, ey);
   paint.angle = angle;
   paint.image = image->handle;
   paint.alpha = alpha;

   CGPaint_create( J, &paint);
}



static void   CGContext_function_quadraticCurveTo(js_State *J)
{
   CGContext  *ctx;
   float      cx, cy, x, y;
   int        offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   cx = js_tonumber( J, 1 + offset);
   cy = js_tonumber( J, 2 + offset);
   x  = js_tonumber( J, 3 + offset);
   y  = js_tonumber( J, 4 + offset);

   CGContextQuadTo( ctx, CGPointMake( cx, cy), CGPointMake( x, y));
   js_pushundefined( J);
}

/* only used globally */
static void   CGContext_function_setStrokeColor(js_State *J)
{
   CGContext   *ctx;
   CGColor             *color;
   int                 offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;

   ctx   = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);
   color = js_touserdata( J, 1 + offset, CGCOLOR_TAG);
   if( color)
      CGContextStrokeColor( ctx, *color);

   js_pushundefined( J);
}


static void   CGContext_function_setStrokePaint(js_State *J)
{
   CGContext   *ctx;
   struct mulle_js_paint *paint;
   int                 offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;

   ctx   = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);
   paint = js_touserdata( J, 1 + offset, CGPAINT_TAG);
   if( paint)
      mulle_js_paint_apply_stroke( ctx, paint);

   js_pushundefined( J);
}



static void   CGContext_function_setFillPaint(js_State *J)
{
   CGContext  *ctx;
   struct mulle_js_paint *paint;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;

   ctx   = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);
   paint = js_touserdata( J, 1 + offset, CGPAINT_TAG);
   if( paint)
      mulle_js_paint_apply_fill( ctx, paint);

   js_pushundefined( J);
}



/* only used globally */
static void   CGContext_function_setTextColor(js_State *J)
{
   CGContext  *ctx;
   CGColor            *textColor;
   CGColor            *backgroundColor;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;

   ctx             = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);
   textColor       = js_touserdata( J, 1 + offset, CGCOLOR_TAG);
   backgroundColor = js_touserdata( J, 2 + offset, CGCOLOR_TAG);

   CGContextTextColor( ctx, *textColor);
   CGContextTextBackgroundColor( ctx, *backgroundColor);
 // TODO: use textColor

   js_pushundefined( J);
}


/* only used globally */
static void   CGContext_function_setFontFace(js_State *J)
{
   CGContext  *ctx;
   char               *name;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;

   ctx   = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);
   name  = (char *) js_tostring( J, 1 + offset);
   CGContextFontFace( ctx, name);

   js_pushundefined( J);
}


static void   CGContext_function_setFontSize(js_State *J)
{
   CGContext_function_generic_float( J, (void(*)(CGContext*,float)) CGContextFontSize);
}


static void   CGContext_function_setFillColor(js_State *J)
{
   CGContext  *ctx;
   CGColor            *color;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;

   ctx   = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);
   color = js_touserdata( J, 1 + offset, CGCOLOR_TAG);
   if( color)
      CGContextFillColor( ctx, *color);

   js_pushundefined( J);
}


/* only used globally */
static void   CGContext_function_setLineCap(js_State *J)
{
   CGContext_function_generic_int( J, (void(*)(CGContext*,int)) CGContextLineCap);
}


/* only used globally */
static void   CGContext_function_setFontBlur(js_State *J)
{
   CGContext_function_generic_float( J, (void(*)(CGContext*,float)) CGContextFontBlur);
}


/* only used globally */
static void   CGContext_function_setTextLetterSpacing(js_State *J)
{
   CGContext_function_generic_float( J, (void(*)(CGContext*,float)) CGContextTextLetterSpacing);
}


/* only used globally */
static void   CGContext_function_setTextLineHeight(js_State *J)
{
   CGContext_function_generic_float( J, (void(*)(CGContext*,float)) CGContextTextLineHeight);
}


/* only used globally */
static void   CGContext_function_setTextAlign(js_State *J)
{
   CGContext_function_generic_int( J, (void(*)(CGContext*,int)) CGContextCombinedTextAlignment);
}


/* only used globally */
static void   CGContext_function_setFontFaceId(js_State *J)
{
   CGContext_function_generic_int( J, (void(*)(CGContext*,int)) CGContextFontFaceId);
}


/* only used globally */
static void   CGContext_function_setPathWinding(js_State *J)
{
   CGContext_function_generic_int( J, (void(*)(CGContext*,int)) CGContextPathWinding);
}


/* only used globally */
static void   CGContext_function_setMiterLimit(js_State *J)
{
   CGContext_function_generic_float( J, CGContextMiterLimit);
}


/* only used globally */
static void   CGContext_function_setStrokeWidth(js_State *J)
{
   CGContext_function_generic_float( J, CGContextStrokeWidth);
}


/* only used globally */
static void   CGContext_function_setGlobalCompositeOperation(js_State *J)
{
   CGContext_function_generic_int( J, (void(*)(CGContext*,int)) CGContextGlobalCompositeOperation);
}


/* only used globally */
static void   CGContext_function_setShapeAntiAlias(js_State *J)
{
   CGContext_function_generic_int( J, (void(*)(CGContext*,int)) CGContextShapeAntiAlias);
}

/* only used globally */
static void   CGContext_function_setBezierTessellation(js_State *J)
{
   CGContext_function_generic_int( J, (void(*)(CGContext*,int)) CGContextBezierTessellation);
}


/* only used globally */
static void   CGContext_function_setGlobalAlpha(js_State *J)
{
   CGContext_function_generic_float( J, CGContextGlobalAlpha);
}


/* only used globally */
static void   CGContext_function_setGlobalCompositeBlendFunc(js_State *J)
{
   CGContext_function_generic_int2( J, (void(*)(CGContext*,int,int)) CGContextGlobalCompositeBlendFunc);
}

/* only used globally */
static void   CGContext_function_setGlobalCompositeBlendFuncSeparate(js_State *J)
{
   CGContext_function_generic_int4( J, (void(*)(CGContext*,int,int,int,int)) CGContextGlobalCompositeBlendFuncSeparate);
}



static void   CGContext_function_fillRect(js_State *J)
{
   CGContext   *ctx;
   CGRect              rect;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   rect.origin.x    = js_tonumber( J, 1 + offset);
   rect.origin.y    = js_tonumber( J, 2 + offset);
   rect.size.width  = js_tonumber( J, 3 + offset);
   rect.size.height = js_tonumber( J, 4 + offset);

   CGContextBeginPath( ctx);
   CGContextRect( ctx, rect);
   CGContextFill( ctx);

   js_pushundefined( J);
}


static void   CGContext_function_fillText(js_State *J)
{
   CGContext  *ctx;
   char               *text;
   float              x, y;
//   float              maxWidth;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   text     = (char *) js_tostring( J, 1 + offset);
   x        = js_tonumber( J, 2 + offset);
   y        = js_tonumber( J, 3 + offset);
   // maxWidth = js_tonumber( J, 4 + offset); // undefine == NAN

   CGContextText( ctx, CGPointMake( x, y), text, text ? strlen( text) : 0);

   js_pushundefined( J);
}


/* only used globally */
static void   CGContext_function_text(js_State *J)
{
   CGContext  *ctx;
   char               *text;
   float              x, y;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   x        = js_tonumber( J, 1 + offset);
   y        = js_tonumber( J, 2 + offset);
   text     = (char *) js_tostring( J, 3 + offset);
   // ignore, can't do it in javascript
   // end       = (char *) js_tostring( J, 4 + offset);

   CGContextText( ctx, CGPointMake( x, y), text, text ? strlen( text) : 0);

   js_pushundefined( J);
}


/* only used globally */
static void   CGContext_function_textBox(js_State *J)
{
   CGContext  *ctx;
   char               *text;
   float              x, y;
   int                offset;
   float              w;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   x    = js_tonumber( J, 1 + offset);
   y    = js_tonumber( J, 2 + offset);
   w    = js_tonumber( J, 3 + offset);
   text = (char *) js_tostring( J, 4 + offset);
   // ignore, can't do it in javascript
   // end       = (char *) js_tostring( J, 5 + offset);

   CGContextTextBox( ctx, CGPointMake( x, y), w, text, text ? strlen( text) : 0);

   js_pushundefined( J);
}


//
// can only do "width" for now
//
static void   CGContext_function_measureText(js_State *J)
{
   CGContext          *ctx;
   char               *text;
   CGTextBoundsInfo   info;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   text = (char *) js_tostring( J, 1 + offset);

   info = CGContextTextBoundsInfo( ctx, CGPointMake( 0, 0), text, text ? strlen( text) : 0);
   js_newobject( J);
   // [xmin,ymin, xmax,ymax]
   js_newnumber( J, info.bounds.size.width);
   js_defproperty( J, -2, "width", JS_DONTENUM);
}


static void   CGContext_function_strokeRect(js_State *J)
{
   CGContext   *ctx;
   CGRect              rect;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   rect.origin.x    = js_tonumber( J, 1 + offset);
   rect.origin.y    = js_tonumber( J, 2 + offset);
   rect.size.width  = js_tonumber( J, 3 + offset);
   rect.size.height = js_tonumber( J, 4 + offset);

   CGContextBeginPath( ctx);
   CGContextRect( ctx, rect);
   CGContextStroke( ctx);

   js_pushundefined( J);
}


static void   CGContext_function_rect(js_State *J)
{
   CGContext  *ctx;
   CGRect     rect;
   int        offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   rect.origin.x    = js_tonumber( J, 1 + offset);
   rect.origin.y    = js_tonumber( J, 2 + offset);
   rect.size.width  = js_tonumber( J, 3 + offset);
   rect.size.height = js_tonumber( J, 4 + offset);

   CGContextRect( ctx, rect);
   js_pushundefined( J);
}


/* only called globally */
static void   CGContext_function_circle(js_State *J)
{
   CGContext  *ctx;
   float      cx, cy, r;
   int        offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   cx = js_tonumber( J, 1 + offset);
   cy = js_tonumber( J, 2 + offset);
   r  = js_tonumber( J, 3 + offset);

   CGContextCircle( ctx, CACircleMakeWithCenterAndRadius( CGPointMake( cx, cy), r));
   js_pushundefined( J);
}


/* only called globally */
static void   CGContext_function_ellipse(js_State *J)
{
   CGContext  *ctx;
   float      cx, cy, rx, ry;
   int        offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   cx = js_tonumber( J, 1 + offset);
   cy = js_tonumber( J, 2 + offset);
   rx = js_tonumber( J, 3 + offset);
   ry = js_tonumber( J, 4 + offset);

   CGContextEllipse( ctx, CGPointMake( cx, cy), rx, ry);
   js_pushundefined( J);
}


/* only called globally */
static void   CGContext_function_scissor(js_State *J)
{
   CGContext  *ctx;
   CGRect     rect;
   int        offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   rect.origin.x    = js_tonumber( J, 1 + offset);
   rect.origin.y    = js_tonumber( J, 2 + offset);
   rect.size.width  = js_tonumber( J, 3 + offset);
   rect.size.height = js_tonumber( J, 4 + offset);

   CGContextScissor( ctx, rect);
   js_pushundefined( J);
}


/* only called globally */
static void   CGContext_function_intersectScissor(js_State *J)
{
   CGContext  *ctx;
   CGRect     rect;
   int        offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   rect.origin.x    = js_tonumber( J, 1 + offset);
   rect.origin.y    = js_tonumber( J, 2 + offset);
   rect.size.width  = js_tonumber( J, 3 + offset);
   rect.size.height = js_tonumber( J, 4 + offset);

   CGContextIntersectScissor( ctx, rect);
   js_pushundefined( J);
}


/* only called globally */
static void   CGContext_function_resetScissor(js_State *J)
{
   CGContext_function_generic( J, CGContextResetScissor);
}



/* only called globally */
static void   CGContext_function_roundedRect(js_State *J)
{
   CGContext  *ctx;
   CGRect             rect;
   float              radius;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   rect.origin.x    = js_tonumber( J, 1 + offset);
   rect.origin.y    = js_tonumber( J, 2 + offset);
   rect.size.width  = js_tonumber( J, 3 + offset);
   rect.size.height = js_tonumber( J, 4 + offset);
   radius           = js_tonumber( J, 5 + offset);
   CGContextRoundedRect( ctx, rect, radius);

   js_pushundefined( J);
}

/* only called globally */
static void   CGContext_function_roundedRectVarying(js_State *J)
{
   CGContext  *ctx;
   float              value[ 8];
   int                offset;
   int                i;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   for( i = 0; i < 8; i++)
      value[ i] = js_tonumber( J, i + 1 + offset);

   {
      CGRect               rect   = CGRectMake( value[0], value[1], value[2], value[3]);
      struct MulleCornerInsets insets = { value[4], value[5], value[6], value[7] };
      CGContextRoundedRectVarying( ctx, rect, insets);
   }
   js_pushundefined( J);
}


static CGColor  getBackgroundColor( js_State *J)
{
   CGColor   black;
   CGColor   *backgroundColor;

   js_getregistry( J, "backgroundColor");
   if( js_isuserdata( J, -1, "CGCOLOR_TAG"))
   {
      backgroundColor = js_touserdata( J, -1, CGCOLOR_TAG);
   }
   else
   {
      black           = CGColorMakeWithHexColor( 0x000000FF);
      backgroundColor = &black;
   }
   js_pop( J, 1);
   return( *backgroundColor);
}


// not working, need to figure out how to erase fb ?
static void   CGContext_function_clearRect(js_State *J)
{
   CGContext  *ctx;
   CGRect             rect;
   CGColor            backgroundColor;
   int                offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   rect.origin.x    = js_tonumber( J, 1 + offset);
   rect.origin.y    = js_tonumber( J, 2 + offset);
   rect.size.width  = js_tonumber( J, 3 + offset);
   rect.size.height = js_tonumber( J, 4 + offset);

   backgroundColor  = getBackgroundColor( J);

   CGContextSave( ctx);
   {
      CGContextBeginPath( ctx);
      CGContextGlobalCompositeOperation( ctx, CGCompositeOperationCopy);
      CGContextFillColor( ctx, backgroundColor);
      CGContextRect( ctx, rect);
      CGContextFill( ctx);
   }
   CGContextRestore( ctx);

   js_pushundefined( J);
}


static void   CGContext_function_drawImage(js_State *J)
{
   CGContext                  *ctx;
   struct mulle_js_cgimage   *image;
   CGRect                     src;
   CGRect                     dst;
   float                      ax, ay;
   int                        offset;

   memset( &dst, 0, sizeof( dst));

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   image = js_touserdata( J, 1, MULLE_JS_CGIMAGE_TAG);
   if( ! image)
   {
      js_pushundefined( J);
      return;
   }

   src.origin.x    = 0;
   src.origin.y    = 0;
   src.size.width  = image->width;
   src.size.height = image->height;

   dst.size        = src.size;

   dst.origin.x    = js_tointeger( J, 2 + offset);
   dst.origin.y    = js_tointeger( J, 3 + offset);

   if( js_isdefined( J, 4 + offset))
   {
      dst.size.width  = js_tointeger( J, 4 + offset);
      dst.size.height = js_tointeger( J, 5 + offset);

      if( js_isdefined( J, 6 + offset))
      {
         src             = dst;
         dst.origin.x    = js_tointeger( J, 6 + offset);
         dst.origin.y    = js_tointeger( J, 7 + offset);

         if( js_isdefined( J, 8 + offset))
         {
            dst.size.width  = js_tointeger( J, 8 + offset);
            dst.size.height = js_tointeger( J, 9 + offset);
         }
      }
   }

	ax = dst.size.width / src.size.width;
	ay = dst.size.height / src.size.height;

	{
	   CGRect patternRect = CGRectMake( dst.origin.x - src.origin.x * ax,
	                                    dst.origin.x - src.origin.y * ay,
	                                    image->width * ax,
	                                    image->height * ay);
	   CGContextSetFillImagePattern( ctx, image->handle, patternRect, 0, 1.0);
	}
	CGContextBeginPath( ctx);
	CGContextRect( ctx, dst);
	CGContextFill( ctx);

   js_pushundefined( J);
}


static void   CGContext_function_beginPath(js_State *J)
{
   CGContext_function_generic( J, CGContextBeginPath);
}


static void   CGContext_function_moveTo(js_State *J)
{
   CGContext  *ctx;
   float      x, y;
   int        offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   x = js_tonumber( J, 1 + offset);
   y = js_tonumber( J, 2 + offset);

   CGContextMoveTo( ctx, CGPointMake( x, y));
   js_pushundefined( J);
}


static void   CGContext_function_lineTo(js_State *J)
{
   CGContext  *ctx;
   float      x, y;
   int        offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   x = js_tonumber( J, 1 + offset);
   y = js_tonumber( J, 2 + offset);

   CGContextLineTo( ctx, CGPointMake( x, y));
   js_pushundefined( J);
}


static void   CGContext_function_fill(js_State *J)
{
   CGContext_function_generic( J, CGContextFill);
}


static void   CGContext_function_stroke(js_State *J)
{
   CGContext_function_generic( J, CGContextStroke);
}


static void   CGContext_function_restore(js_State *J)
{
   CGContext_function_generic( J, (void(*)(CGContext*)) CGContextRestore);
}



static void   CGContext_function_rotate(js_State *J)
{
   CGContext_function_generic_float( J, (void(*)(CGContext*,float)) CGContextRotate);
}


static void   CGContext_function_skewX(js_State *J)
{
   CGContext_function_generic_float( J, (void(*)(CGContext*,float)) CGContextSkewX);
}


static void   CGContext_function_skewY(js_State *J)
{
   CGContext_function_generic_float( J, (void(*)(CGContext*,float)) CGContextSkewY);
}


static void   CGContext_function_scale(js_State *J)
{
   CGContext  *ctx;
   float      x, y;
   int        offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   x = js_tonumber( J, 1 + offset);
   y = js_tonumber( J, 2 + offset);

   CGContextScale( ctx, CGVectorMake( x, y));
   js_pushundefined( J);
}


static void   CGContext_function_translate(js_State *J)
{
   CGContext  *ctx;
   float      x, y;
   int        offset;

   offset = 1;
   if( ! js_isuserdata( J, 0 + offset, CGCONTEXT_TAG))
      offset = 0;
   ctx = js_touserdata( J, 0 + offset, CGCONTEXT_TAG);

   x = js_tonumber( J, 1 + offset);
   y = js_tonumber( J, 2 + offset);

   CGContextTranslate( ctx, CGPointMake( x, y));
   js_pushundefined( J);
}


static void  global_function_degToRad(js_State *J)
{
   double   value;

   value = js_tonumber( J, 1);
   js_pushnumber( J, CADegreesToAngle( value));
}


static void  global_function_radToDeg(js_State *J)
{
   double   value;

   value = js_tonumber( J, 1);
   js_pushnumber( J, CAAngleToDegrees( value));
}

/*
 * Color functions
 */
#define CGColor_function_createGeneric   mulle_js_push_CGColor


static void  CGColor_function_createRGBf(js_State *J)
{
   float              rgba[ 3];
   CGColor    color;

   rgba[ 0] = js_tonumber( J, 1);
   rgba[ 1] = js_tonumber( J, 2);
   rgba[ 2] = js_tonumber( J, 3);

   color = CGColorMakeWithRGB( rgba[ 0], rgba[ 1], rgba[ 2]);
   CGColor_function_createGeneric( J, color);
}


static void  CGColor_function_createRGBAf(js_State *J)
{
   float              rgba[ 4];
   CGColor    color;

   rgba[ 0] = js_tonumber( J, 1);
   rgba[ 1] = js_tonumber( J, 2);
   rgba[ 2] = js_tonumber( J, 3);
   rgba[ 3] = js_tonumber( J, 4);

   color = CGColorMakeWithRGBA( rgba[ 0], rgba[ 1], rgba[ 2], rgba[ 3]);
   CGColor_function_createGeneric( J, color);
}


static void  CGColor_function_createHSL(js_State *J)
{
   float              hsl[ 3];
   CGColor    color;

   hsl[ 0] = js_tonumber( J, 1);
   hsl[ 1] = js_tonumber( J, 2);
   hsl[ 2] = js_tonumber( J, 3);

   color = CGColorMakeWithHSL( hsl[ 0], hsl[ 1], hsl[ 2]);
   CGColor_function_createGeneric( J, color);
}


static void  CGColor_function_createLerpRGBA(js_State *J)
{
   float              value;
   CGColor    *color1;
   CGColor    *color2;
   CGColor    color;

   color1 = js_touserdata( J, 1, CGCOLOR_TAG);
   color2 = js_touserdata( J, 2, CGCOLOR_TAG);
   value  = js_tonumber( J, 3);

   if( color1 && color2)
   {
      color = CGColorInterpolate( *color1, *color2, value);
      CGColor_function_createGeneric( J, color);
   }
}


static void  CGColor_function_createFromCString(js_State *J)
{
   char               *s;
   CGColor    color;

   s     = (char *) js_tostring( J, 1);
   color = CGColorMakeWithUTF8String( s);

   CGColor_function_createGeneric( J, color);
}


typedef void  CGContextPropertyFunction( CGContext *, js_State *);

struct mulle_cstringfunctionpointerpair
{
   char                        *name;
   CGContextPropertyFunction  *f;
};


static struct mulle_cstringfunctionpointerpair
   *mulle_cstringfunctionpointerpair_bsearch( struct mulle_cstringfunctionpointerpair *buf,
                                              unsigned int n,
                                              char *search)
{
   int                                       first;
   int                                       diff;
   int                                       last;
   int                                       middle;
   struct mulle_cstringfunctionpointerpair   *p;

   assert( search);

   first  = 0;
   last   = n - 1;
   middle = (first + last) / 2;

   while( first <= last)
   {
      p    = &buf[ middle];
      diff = strcmp( p->name, search);
      if( diff <= 0)
      {
         if( ! diff)
            return( p);

         first = middle + 1;
      }
      else
         last = middle - 1;

      middle = (first + last) / 2;
   }

   return( NULL);
}


static void   CGContext_setter_GlobalAlpha( CGContext *ctx, js_State *J)
{
   float   value;

   value = js_tonumber( J, -1);
   CGContextGlobalAlpha(ctx, value);
}


static int   parse_composite_operation( char *s)
{
   if( ! s)
      return( CGCompositeOperationSourceOver);
   switch( *s)
   {
   case 's' :
      if( ! strncmp( "source-", s, 7))
      {
         s += 7;
         if( ! strcmp( "atop", s))
            return( CGCompositeOperationAtop);
         if( ! strcmp( "in", s))
            return( CGCompositeOperationSourceIn);
         if( ! strcmp( "out", s))
            return( CGCompositeOperationSourceOut);
         return( CGCompositeOperationSourceOver);
      }
   case 'd' :
      if( ! strncmp( "destination-", s, 12))
      {
         s += 12;
         if( ! strcmp( "atop", s))
            return( CGCompositeOperationDestinationAtop);
         if( ! strcmp( "in", s))
            return( CGCompositeOperationDestinationIn);
         if( ! strcmp( "out", s))
            return( CGCompositeOperationDestinationOut);
         if( ! strcmp( "over", s))
            return( CGCompositeOperationDestinationOut);
         return( CGCompositeOperationSourceOver);
      }
   case 'l' :
      if( ! strcmp( "lighter", s))
         return( CGCompositeOperationLighter);
   case 'c' :
      if( ! strcmp( "copy", s))
         return( CGCompositeOperationCopy);
       // penalize mistakes
   case 'x' :
      if( ! strcmp( "xor", s))
         return( CGCompositeOperationXOR);
   }
   return( CGCompositeOperationSourceOver);
}


static void   CGContext_setter_GlobalCompositeOperation( CGContext *ctx, js_State *J)
{
   int        value;
   char       *s;

   s     = (char *) js_tostring( J, -1);
   value = parse_composite_operation( s);
   CGContextGlobalCompositeOperation(ctx, value);
}


static void   CGContext_setter_LineCap( CGContext *ctx, js_State *J)
{
   char       *s;
   int        cap;

   cap = CGLineCapButt;
   s    = (char *) js_tostring( J, -1);
   if( ! strcmp( s, "round"))
      cap = CGLineCapRound;
   else
      if( ! strcmp( s, "square"))
       cap = CGLineCapSquare;

   CGContextLineCap(ctx, cap);
}


static void   CGContext_setter_LineJoin( CGContext *ctx, js_State *J)
{
   char   *s;
   int    join;

   join = CGLineCapMiter;
   s    = (char *) js_tostring( J, -1);
   if( ! strcmp( s, "round"))
      join = CGLineCapRound;
   else
      if( ! strcmp( s, "bevel"))
       join = CGLineCapBevel;

   CGContextLineJoin(ctx, join);
}


static void   CGContext_setter_LineWidth( CGContext *ctx, js_State *J)
{
   float   value;

   value = js_tonumber( J, -1);
   CGContextStrokeWidth(ctx, value);
}


static void   CGContext_setter_MiterLimit( CGContext *ctx, js_State *J)
{
   float   value;

   value = js_tonumber( J, -1);
   CGContextMiterLimit(ctx, value);
}


static void   CGContext_setter_FillStyle( CGContext *ctx, js_State *J)
{
   char               *style;
   CGColor            backgroundColor;
   CGColor            color;
   struct mulle_js_paint *paint;

   if( ! js_isstring( J, -1))
   {
      paint = js_touserdata( J, -1, CGPAINT_TAG);
      if( paint)
         mulle_js_paint_apply_fill(ctx, paint);
      return;
   }

   style = (char *) js_tostring( J, -1);
   color = CGColorMakeWithUTF8String( style);

   backgroundColor = getBackgroundColor( J);

   CGContextTextColor( ctx, color);
   CGContextTextBackgroundColor( ctx, backgroundColor);
 // TODO: use textColor
   CGContextFillColor( ctx, color);
}


static void   CGContext_setter_Font( CGContext *ctx, js_State *J)
{
   char        *fontname;
   char        *end;
   float       fontsize;
  // CGContext   *context;

   fontname = (char *) js_tostring( J, -1);
   if( ! fontname)
      return;

   // TODO: locale ??
   fontsize = strtod( fontname, &end);
   if( end != fontname)
   {
      fontname = end;
      if( ! strncmp( "px", fontname, 2))
        fontname += 2;
   }
   else
      fontsize = 10.0;

   while( *fontname == ' ')
      ++fontname;

	CGContextFontSize( ctx, fontsize);
   if( *fontname)
      CGContextFontFace( ctx, fontname);
//
// MEMO: no worky, userptr is the OpenGL context, we'd need another userdata
//       pointer in there. 
//   
//      [context useFontWithNameUTF8String:fontName];
}



static void   CGContext_setter_StrokeStyle( CGContext *ctx, js_State *J)
{
   char                  *style;
   CGColor               color;
   struct mulle_js_paint *paint;

   if( js_isstring( J, -1))
   {
      style = (char *) js_tostring( J, -1);
      color = CGColorMakeWithUTF8String( style);
      CGContextStrokeColor(ctx, color);
      return;
   }

   paint = js_touserdata( J, -1, CGPAINT_TAG);
   if( paint)
      mulle_js_paint_apply_stroke(ctx, paint);
}


static void   CGContext_setter_TextAlign( CGContext *ctx, js_State *J)
{
   int    align;
   char   *s;

   align = CGTextAlignCenter|CGTextAlignMiddle;

   // start, end, left, right or center

   s = (char *) js_tostring( J, -1);
   if( s)
   {
      switch( *s)
      {
      case 's' :
         if( ! strcmp( "start", s))
            align = CGTextAlignLeft|CGTextAlignMiddle;  // locale ?
         break;
      case 'e' :
         if( ! strcmp( "end", s))
            align = CGTextAlignRight|CGTextAlignMiddle;  // locale ?
         break;
      case 'l' :
         if( ! strcmp( "left", s))
            align = CGTextAlignLeft|CGTextAlignMiddle;
         break;
      case 'r' :
         if( ! strcmp( "right", s))
            align = CGTextAlignRight|CGTextAlignMiddle;
         break;
      case 'c' :
         if( ! strcmp( "center", s))
            align = CGTextAlignCenter|CGTextAlignMiddle;
         break;
      }
   }
   CGContextCombinedTextAlignment(ctx, align);
}


// data           -
// fillStyle
// font
// globalAlpha
// globalCompositeOperation
// height         -
// lineCap
// lineJoin
// lineWidth
// miterLimit
// shadowBlur 	   -
// shadowColor 	-
// shadowOffsetX 	-
// shadowOffsetY 	-
// strokeStyle
// textAlign
// textBaseline 	-
// width

static struct mulle_cstringfunctionpointerpair   propertykey_table[] =
{
   { "fillStyle",    CGContext_setter_FillStyle    },
   { "font",         CGContext_setter_Font         },
   { "globalAlpha",  CGContext_setter_GlobalAlpha  },
   { "globalCompositeOperation", CGContext_setter_GlobalCompositeOperation },
   { "lineCap",      CGContext_setter_LineCap      },
   { "lineJoin",     CGContext_setter_LineJoin     },
   { "lineWidth",    CGContext_setter_LineWidth    },
   { "miterLimit",   CGContext_setter_MiterLimit   },
   { "strokeStyle",  CGContext_setter_StrokeStyle  },
   { "textAlign",    CGContext_setter_TextAlign    }
};


CGContextPropertyFunction  *mulle_propertyname_to_function( char *name)
{
   struct mulle_cstringfunctionpointerpair   *pair;

   if( ! name)
      return( 0);

   pair = mulle_cstringfunctionpointerpair_bsearch( propertykey_table,
                                            sizeof( propertykey_table) / sizeof( propertykey_table[ 0]),
                                            name);
   if( ! pair)
      return( 0);
   return( pair->f);
}


static int   CGContext_GetProperty(js_State *J, void *userdata, const char *key)
{
   if( mulle_propertyname_to_function( (char *) key))
   {
      js_pushnumber( J, 0);
      return 1;
   }
   return 0;
}


static int   CGContext_PutProperty(js_State *J, void *userdata, const char *key)
{
   CGContext           *ctx = userdata;
   CGContextPropertyFunction  *f;

   f = mulle_propertyname_to_function( (char *) key);
   if( f)
   {
      (*f)( ctx, J);
      return 1;      // not popping because it crashes
   }
   return( 0);
}



static struct mulle_js_function_table  CGContext_function_table[] =
{
// arc()
// arcTo()
// beginPath()
// bezierCurveTo()
// clearRect()
// clip() 	              can only clip to rectangles (add clipRect ?)
// closePath()
// createEvent() 	        TODO ???
// createImageData()      TODO
// createLinearGradient()
// createPattern()
// createRadialGradient()
// drawImage()
// fill()
// fillRect()
// fillText()
// getContext() 	        TODO  ???
// getImageData()         TODO
// isPointInPath() 	     not currently supported
// lineTo()
// measureText() 	        TODO
// moveTo()
// putImageData()         TODO
// quadraticCurveTo()
// rect()
// restore()
// rotate()
// save()
// scale()
// setTransform()
// stroke()
// strokeRect()
// strokeText()           TODO ???
// toDataURL()            TODO ???
// transform()
// translate()

   mulle_js_define( CGContext_function_arc, 6),
   mulle_js_define( CGContext_function_arcTo, 5),
   mulle_js_define( CGContext_function_beginPath, 0 ),
   mulle_js_define( CGContext_function_bezierCurveTo, 6),
   mulle_js_define( CGContext_function_clearRect, 4),  // needs fixing
   mulle_js_define( CGContext_function_closePath, 0),
   mulle_js_define( CGContext_function_createLinearGradient, 4),
   mulle_js_define( CGContext_function_createPattern, 2),
   mulle_js_define( CGContext_function_createRadialGradient, 6),
   mulle_js_define( CGContext_function_drawImage, 9),
   mulle_js_define( CGContext_function_fill, 0),
   mulle_js_define( CGContext_function_fillRect, 4),
   mulle_js_define( CGContext_function_fillText, 4),
   mulle_js_define( CGContext_function_lineTo, 2),
   mulle_js_define( CGContext_function_measureText, 1),
   mulle_js_define( CGContext_function_moveTo, 2),
   mulle_js_define( CGContext_function_quadraticCurveTo, 4),
   mulle_js_define( CGContext_function_rect, 4),
   mulle_js_define( CGContext_function_restore, 0),
   mulle_js_define( CGContext_function_rotate, 1),
   mulle_js_define( CGContext_function_save, 0),
   mulle_js_define( CGContext_function_scale, 2),
   mulle_js_define( CGContext_function_setTransform, 6),
   mulle_js_define( CGContext_function_stroke, 0),
   mulle_js_define( CGContext_function_strokeRect, 4),
   mulle_js_define( CGContext_function_translate, 2),
   mulle_js_define( CGContext_function_transform, 6),
   { NULL, 0 }
};


static void   mulle_js_initCGContext( js_State *J)
{
   char   *s;

   if( mulle_js_isdefined_registry( J, "cgContext"))
      return;

// create a new property object
   js_getglobal( J, "Object");
   js_getproperty( J, -1, "prototype");
   js_newobject( J);

   // our object ( now on the stack)

   {
      struct mulle_js_function_table   *p;

      for( p = CGContext_function_table; p->name; ++p)
      {
         s = strrchr( p->name, '_');
         assert( s);
         ++s;

         js_newcfunction( J, p->f, p->name, p->n_args);
         js_defproperty( J, -2, s, JS_DONTENUM);
      }
   }
   js_newcconstructor( J, 0, 0, "cgContext", 0);
   js_setregistry( J, "cgContext");
}


void   mulle_js_push_CGContext( js_State *J, void *pointer, float w, float h)
{
   js_getregistry(J, "cgContext");
   js_getproperty(J, -1, "prototype");
   js_newuserdatax(J,
                  CGCONTEXT_TAG,
                  pointer,
                  CGContext_GetProperty,
                  CGContext_PutProperty,
                  0,
                  0);

   js_newnumber( J, w);
   js_defproperty(J, -2, "width", JS_DONTENUM|JS_READONLY);
   js_newnumber( J, h);
   js_defproperty( J, -2, "height", JS_DONTENUM|JS_READONLY);
}



/*
 * Paint
 */
static void   CGPaint_prototype_addColorStop( js_State *J)
{
   struct mulle_js_paint *paint;
   char              *style;
   CGColor           color;
   double            offset;

   paint  = js_touserdata( J, 0, CGPAINT_TAG);
   offset = js_tonumber( J, 1);
   style  = (char *) js_tostring( J, 2 + offset);
   color  = CGColorMakeWithUTF8String( style);

   if( offset == 0.0)
      paint->innerColor = color;
   else
      if( offset == 1.0)
         paint->outerColor = color;

   js_pushundefined( J);
}


static struct mulle_js_function_table  CGPaint_function_table[] =
{
   mulle_js_define( CGPaint_prototype_addColorStop, 2),
   { NULL, 0 }
};


static void   mulle_js_initCGPaint( js_State *J)
{
   char   *s;

   if( mulle_js_isdefined_registry( J, CGPAINT_TAG))
      return;

// create a new property object
   js_getglobal( J, "Object");
   js_getproperty( J, -1, "prototype");
   js_newobject(J);

   // our object ( now on the stack)

   {
      struct mulle_js_function_table   *p;

      for( p = CGPaint_function_table; p->name; ++p)
      {
         s = strrchr( p->name, '_');
         assert( s);
         ++s;

         js_newcfunction( J, p->f, p->name, p->n_args);
         js_defproperty( J, -2, s, JS_DONTENUM);
      }
   }

  	js_newcconstructor( J, 0, 0, CGPAINT_TAG, 0);
   js_setregistry( J, CGPAINT_TAG);
}



static void   CGColor_free( js_State *J, void *data)
{
   mulle_free( data);
}


void  mulle_js_push_CGColor(js_State *J, CGColor color)
{
   CGColor    *pointer;

   pointer  = mulle_malloc( sizeof( CGColor));
   *pointer = color;

   js_getregistry( J, CGCOLOR_TAG);
   js_getproperty( J, -1, "prototype");
   js_newuserdatax( J,
                   CGCOLOR_TAG,
                   pointer,
                   0,
                   0,
                   0,
                   CGColor_free);
}


static void   mulle_js_initCGColor( js_State *J)
{
   if( mulle_js_isdefined_registry( J, CGCOLOR_TAG))
      return;

// create a new property object
   js_getglobal( J, "Object");
   js_getproperty( J, -1, "prototype");
   js_newobject(J);

   // our object ( now on the stack)
  	js_newcconstructor( J, 0, 0, CGCOLOR_TAG, 0);
   js_setregistry( J, CGCOLOR_TAG);
}


/*
 * Image
 */
static void   MulleJSImage_free( js_State *J, void *data)
{
   mulle_free( data);
}


void   mulle_js_push_CGImage( js_State *J, int handle, float w, float h, int flags)
{
   struct mulle_js_cgimage   *pointer;

   pointer         = mulle_malloc( sizeof( struct mulle_js_cgimage));
   pointer->handle = handle;
   pointer->width  = w;
   pointer->height = h;
   pointer->flags  = flags;

   js_getregistry(J, MULLE_JS_CGIMAGE_TAG);
   js_getproperty(J, -1, "prototype");
   js_newuserdatax(J,
                   MULLE_JS_CGIMAGE_TAG,
                   pointer,
                   0,
                   0,
                   0,
                   MulleJSImage_free);
}


static void   mulle_js_initCGImage( js_State *J)
{
// create a new property object
   js_getglobal(J, "Object");
   js_getproperty(J, -1, "prototype");
   js_newobject(J);

   // our object ( now on the stack)

  	js_newcconstructor(J, 0, 0, MULLE_JS_CGIMAGE_TAG, 0);
   js_setregistry( J, MULLE_JS_CGIMAGE_TAG);
}


#define cg_constant_make( def)  { #def, def }

static struct
{
   char  *name;
   int   value;
} cg_constants[] =
{
   cg_constant_make( CARotationDirectionCounterClockWise),
   cg_constant_make( CARotationDirectionClockWise),

   cg_constant_make( CGPathFillStyleSolid),
   cg_constant_make( CGPathFillStyleHole),

   cg_constant_make( CGLineCapButt),
   cg_constant_make( CGLineCapRound),
   cg_constant_make( CGLineCapSquare),
   cg_constant_make( CGLineCapBevel),
   cg_constant_make( CGLineCapMiter),

   cg_constant_make( CGTextAlignLeft),
   cg_constant_make( CGTextAlignCenter),
   cg_constant_make( CGTextAlignRight),
   cg_constant_make( CGTextAlignTop),
   cg_constant_make( CGTextAlignMiddle),
   cg_constant_make( CGTextAlignBottom),
   cg_constant_make( CGTextAlignBaseline),

   cg_constant_make( CGBlendFactorZero),
   cg_constant_make( CGBlendFactorOne),
   cg_constant_make( CGBlendFactorSrcColor),
   cg_constant_make( CGBlendFactorOneMinusSrcColor),
   cg_constant_make( CGBlendFactorDstColor),
   cg_constant_make( CGBlendFactorOneMinusDstColor),
   cg_constant_make( CGBlendFactorSrcAlpha),
   cg_constant_make( CGBlendFactorOneMinusSrcAlpha),
   cg_constant_make( CGBlendFactorDstAlpha),
   cg_constant_make( CGBlendFactorOneMinusDstAlpha),
   cg_constant_make( CGBlendFactorSrcAlphaSaturate),

   cg_constant_make( CGCompositeOperationSourceOver),
   cg_constant_make( CGCompositeOperationSourceIn),
   cg_constant_make( CGCompositeOperationSourceOut),
   cg_constant_make( CGCompositeOperationAtop),
   cg_constant_make( CGCompositeOperationDestinationOver),
   cg_constant_make( CGCompositeOperationDestinationIn),
   cg_constant_make( CGCompositeOperationDestinationOut),
   cg_constant_make( CGCompositeOperationDestinationAtop),
   cg_constant_make( CGCompositeOperationLighter),
   cg_constant_make( CGCompositeOperationCopy),
   cg_constant_make( CGCompositeOperationXOR),
};


#define cg_global_function_make( f, name, n)  { (js_CFunction) f, name, n }

static struct
{
   js_CFunction  f;
   char          *name;
   int            n_args;
} cg_global_functions[] =
{
   cg_global_function_make( CGContext_function_arc, "cgArc", 7),
   cg_global_function_make( CGContext_function_arcTo, "cgArcTo", 6),
   cg_global_function_make( CGContext_function_beginPath, "cgBeginPath", 1),
   cg_global_function_make( CGContext_function_bezierCurveTo, "cgBezierTo", 7),
   cg_global_function_make( CGContext_global_function_boxGradient, "cgBoxGradient", 9),
   cg_global_function_make( CGContext_function_circle, "cgCircle", 5),
   cg_global_function_make( CGContext_function_closePath, "cgClosePath", 1),
   cg_global_function_make( CGContext_function_ellipse, "cgEllipse", 5),
   cg_global_function_make( CGContext_function_fill, "cgFill", 1),
   cg_global_function_make( CGContext_function_imagePattern, "cgImagePattern", 8),
   cg_global_function_make( CGContext_function_intersectScissor, "cgIntersectScissor", 5),
   cg_global_function_make( CGContext_global_function_linearGradient, "cgLinearGradient", 7),
   cg_global_function_make( CGContext_function_lineTo, "cgLineTo", 3),
   cg_global_function_make( CGContext_function_moveTo, "cgMoveTo", 3),
   cg_global_function_make( CGContext_function_quadraticCurveTo, "cgQuadTo", 5),
   cg_global_function_make( CGContext_global_function_radialGradient, "cgRadialGradient", 7),
   cg_global_function_make( CGContext_function_rect, "cgRect", 5),
   cg_global_function_make( CGContext_function_resetScissor, "cgResetScissor", 1),
   cg_global_function_make( CGContext_function_resetTransform, "cgResetTransform", 1),
   cg_global_function_make( CGContext_function_restore, "cgRestore", 1),
   cg_global_function_make( CGContext_function_rotate, "cgRotate", 2),
   cg_global_function_make( CGContext_function_roundedRect, "cgRoundedRect", 6),
   cg_global_function_make( CGContext_function_roundedRectVarying, "cgRoundedRectVarying", 9),
   cg_global_function_make( CGContext_function_save, "cgSave", 1),
   cg_global_function_make( CGContext_function_scale, "cgScale", 3),
   cg_global_function_make( CGContext_function_scissor, "cgScissor", 5),
   cg_global_function_make( CGContext_function_setBezierTessellation, "cgBezierTessellation", 2),
   cg_global_function_make( CGContext_function_setFillColor, "cgFillColor", 2),
   cg_global_function_make( CGContext_function_setFillPaint, "cgFillPaint", 2),
   cg_global_function_make( CGContext_function_setFontBlur, "cgFontBlur", 2),
   cg_global_function_make( CGContext_function_setFontFace, "cgFontFace", 2),
   cg_global_function_make( CGContext_function_setFontFaceId, "cgFontFaceId", 2),
   cg_global_function_make( CGContext_function_setFontSize, "cgFontSize", 2),
   cg_global_function_make( CGContext_function_setGlobalAlpha, "cgGlobalAlpha", 2),
   cg_global_function_make( CGContext_function_setGlobalCompositeBlendFunc, "cgGlobalCompositeBlendFunc", 3),
   cg_global_function_make( CGContext_function_setGlobalCompositeBlendFuncSeparate, "cgGlobalCompositeBlendFuncSeparate", 5),
   cg_global_function_make( CGContext_function_setGlobalCompositeOperation, "cgGlobalCompositeOperation", 2),
   cg_global_function_make( CGContext_function_setLineCap, "cgLineCap", 2),
   cg_global_function_make( CGContext_function_setMiterLimit, "cgMiterLimit", 2),
   cg_global_function_make( CGContext_function_setPathWinding, "cgPathWinding", 2),
   cg_global_function_make( CGContext_function_setShapeAntiAlias, "cgShapeAntiAlias", 2),
   cg_global_function_make( CGContext_function_setStrokeColor, "cgStrokeColor", 2),
   cg_global_function_make( CGContext_function_setStrokePaint, "cgStrokePaint", 2),
   cg_global_function_make( CGContext_function_setStrokeWidth, "cgStrokeWidth", 2),
   cg_global_function_make( CGContext_function_setTextAlign, "setTextAlign", 2),
   cg_global_function_make( CGContext_function_setTextColor, "cgTextColor", 3),
   cg_global_function_make( CGContext_function_setTextLetterSpacing, "cgTextLetterSpacing", 2),
   cg_global_function_make( CGContext_function_setTextLineHeight, "cgTextLineHeight", 2),
   cg_global_function_make( CGContext_function_skewX, "cgSkewX", 2),
   cg_global_function_make( CGContext_function_skewY, "cgSkewY", 2),
   cg_global_function_make( CGContext_function_stroke, "cgStroke", 1),
   cg_global_function_make( CGContext_function_text, "cgText", 5),
   cg_global_function_make( CGContext_function_textBox, "cgTextBox", 6),
   cg_global_function_make( CGContext_function_transform, "cgTransform", 7),
   cg_global_function_make( CGContext_function_translate, "cgTranslate", 3)
};


static void   mulle_js_initCG( js_State *J)
{
   int   i;

   if( mulle_js_isdefined_global( J, "NULL"))
      return;

   for( i = 0; i < sizeof( cg_global_functions) / sizeof( cg_global_functions[ 0]); i++)
   {
      js_newcfunction( J, cg_global_functions[ i].f,
                         cg_global_functions[ i].name,
                         cg_global_functions[ i].n_args);
      js_setglobal( J, cg_global_functions[ i].name);
   }


   for( i = 0; i < sizeof( cg_constants) / sizeof( cg_constants[ 0]); i++)
   {
      js_newnumber( J, (double) cg_constants[ i].value);
      js_setglobal( J, cg_constants[ i].name);
   }

   /*
    *
    */

   js_newcfunction( J, CGColor_function_createRGBf, "cgRGBf", 3);
   js_setglobal( J, "cgRGBf");

   js_newcfunction( J, CGColor_function_createRGBAf, "cgRGBAf", 4);
   js_setglobal( J, "cgRGBAf");

   js_newcfunction( J, CGColor_function_createLerpRGBA, "cgLerpRGBA", 3);
   js_setglobal( J, "cgLerpRGBA");

   js_newcfunction( J, CGColor_function_createHSL, "cgHSL", 3);
   js_setglobal( J, "cgHSL");

   js_newcfunction( J, CGColor_function_createFromCString, "CGColorMakeWithUTF8String", 2);
   js_setglobal( J, "CGColorMakeWithUTF8String");

   /*
    *
    */
   js_newcfunction( J, global_function_degToRad, "cgDegToRad", 1);
   js_setglobal( J, "cgDegToRad");

   js_newcfunction( J, global_function_radToDeg, "cgRadToDeg", 1);
   js_setglobal( J, "cgRadToDeg");

   js_pushundefined(J);
   js_setglobal( J, "NULL");
}



// @property( assign) NSUInteger  value;
// @property( retain) id          other;

// - (id) method:(id) other;
void  mulle_js_init_cgcontext_canvas( void *J)
{
   mulle_js_initCGContext( J);
   mulle_js_initCGPaint( J);
   mulle_js_initCGImage( J);
   mulle_js_initCGColor( J);
}


void  mulle_js_init_cgcontext_global( void *J)
{
   mulle_js_initCGPaint( J);
   mulle_js_initCGColor( J);
   mulle_js_initCGImage( J);
   mulle_js_initCG( J);
}
