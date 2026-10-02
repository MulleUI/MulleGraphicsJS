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


#define CGPOINT_TAG   "CGPoint"
//#define CGSIZE_TAG    "CGSize"
//#define CGRECT_TAG    "CGRect"
//#define CGVECTOR_TAG  "CGVector"


/*
 * CGPoint
 */
static void   mulle_js_CGPoint_free( js_State *J, void *data)
{
   mulle_free( data);
}


void   mulle_js_push_CGPoint( js_State *J, CGPoint point)
{
   struct CGPoint   *p;

   p  = mulle_malloc( sizeof( struct CGPoint));
   *p = point;

   js_getregistry(J, MULLE_JS_CGPOINT_TAG);
   js_getproperty(J, -1, "prototype");
   js_newuserdatax(J,
                   MULLE_JS_CGPOINT_TAG,
                   p,
                   0,
                   0,
                   0,
                   mulle_js_CGPoint_free);
}

//static struct mulle_js_function_table  CGPoint_function_table[] =
//{
//   mulle_js_define( CGPoint_prototype_x, 0),
//   mulle_js_define( CGPoint_prototype_y, 0),
//   { NULL, 0 }
//};
//

static void   mulle_js_init_CGPoint( js_State *J)
{
// create a new property object
   js_getglobal(J, "Object");
   js_getproperty(J, -1, "prototype");
   js_newobject(J);

//   {
//      struct mulle_js_function_table   *p;
//
//      for( p = CGPoint_function_table; p->name; ++p)
//      {
//         s = strrchr( p->name, '_');
//         assert( s);
//         ++s;
//
//         js_newcfunction( J, p->f, p->name, p->n_args);
//         js_defproperty( J, -2, s, JS_DONTENUM);
//      }
//   }
   // our object ( now on the stack)

  	js_newcconstructor(J, 0, 0, MULLE_JS_CGPOINT_TAG, 0);
   js_setregistry( J, MULLE_JS_CGPOINT_TAG);
}

//
//#define layout_constant_make( def)  { #def, def }
//
//static struct
//{
//   char  *name;
//   int   value;
//} layout_constants[] =
//{
//};
//
//
//#define layout_global_function_make( f, name, n)  { (js_CFunction) f, name, n }
//
//static struct
//{
//   js_CFunction  f;
//   char          *name;
//   int            n_args;
//} layout_global_functions[] =
//{
//};
//
//


void  mulle_js_init_layout( void *J)
{
   mulle_js_init_CGPoint( J);
}
