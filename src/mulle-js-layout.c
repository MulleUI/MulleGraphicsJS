//
// Copyright (c) 2020 Nat!, Mulle kybernetiK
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
   struct NVGcontext    *nvg;
   char                 *s;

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
