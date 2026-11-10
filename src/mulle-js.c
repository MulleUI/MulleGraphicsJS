//
//  mulle-js.c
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

#include "include-private.h"

#include "mulle-js-private.h"

#include <assert.h>
#include <limits.h>
#include <math.h>
#include <stdarg.h>
#include <string.h>


/*
 * Reading arguments
 *
 * A C function gets its arguments as a value array. Nothing is optional in
 * *this* API -- an argument a script left out is undefined, not absent -- so
 * "is it there" is a question about argc, and every reader has to decide what
 * undefined means for it.
 */
int   mulle_js_has_argument( int argc, int i)
{
   return( i >= 0 && i < argc);
}


double   mulle_js_number_argument( JSContext *ctx, int argc, JSValue *argv, int i)
{
   double   value;

   if( ! mulle_js_has_argument( argc, i))
      return( NAN);

   value = NAN;
   if( JS_ToNumber( ctx, &value, argv[ i]))
      return( NAN);
   return( value);
}


int   mulle_js_int_argument( JSContext *ctx, int argc, JSValue *argv, int i)
{
   double   value;

   value = mulle_js_number_argument( ctx, argc, argv, i);
   if( isnan( value))
      return( 0);
   if( value >= (double) INT_MAX)
      return( INT_MAX);
   if( value <= (double) INT_MIN)
      return( INT_MIN);
   return( (int) value);
}


/*
 * mquickjs has no ToBoolean in its C API, so truthiness here is the number
 * one. That is what every caller in this library wants: the arguments tested
 * for truth are an arc's direction and the antialiasing switch, and both are
 * written as numbers or as true/false (which convert to 1 and 0).
 */
int   mulle_js_boolean_argument( JSContext *ctx, int argc, JSValue *argv, int i)
{
   double   value;

   if( ! mulle_js_has_argument( argc, i))
      return( 0);
   if( JS_IsBool( argv[ i]))
      return( argv[ i] == JS_NewBool( 1));

   value = mulle_js_number_argument( ctx, argc, argv, i);
   return( ! isnan( value) && value != 0.0);
}


char   *mulle_js_copy_argument( JSContext *ctx, int argc, JSValue *argv, int i)
{
   JSCStringBuf   buf;
   const char     *s;
   char           *copy;
   size_t         len;

   if( ! mulle_js_has_argument( argc, i))
      return( NULL);
   if( ! JS_IsString( ctx, argv[ i]))
      return( NULL);

   s = JS_ToCStringLen( ctx, &len, argv[ i], &buf);
   if( ! s)
      return( NULL);

   copy = mulle_malloc( len + 1);
   memcpy( copy, s, len);
   copy[ len] = 0;
   return( copy);
}


/*
 * Host objects
 *
 * See mulle-js-private.h for why these are "void *" class objects with a tag
 * property and a prototype of their own.
 */
void   mulle_js_set_number_property( JSContext *ctx,
                                     JSValue object,
                                     char *key,
                                     double value)
{
   JSGCRef   object_ref;
   JSGCRef   value_ref;

   JS_AddGCRef( ctx, &object_ref);
   JS_AddGCRef( ctx, &value_ref);

   object_ref.val = object;
   value_ref.val  = JS_NewFloat64( ctx, value);
   if( ! JS_IsException( value_ref.val))
      JS_SetPropertyStr( ctx, object_ref.val, key, value_ref.val);

   JS_DeleteGCRef( ctx, &value_ref);
   JS_DeleteGCRef( ctx, &object_ref);
}


JSValue   mulle_js_get_property( JSContext *ctx, JSValue object, char *key)
{
   return( JS_GetPropertyStr( ctx, object, key));
}


double   mulle_js_number_property( JSContext *ctx, JSValue object, char *key)
{
   JSValue   value;
   double    result;

   value = JS_GetPropertyStr( ctx, object, key);
   if( JS_IsException( value) || JS_IsUndefined( value) || JS_IsNull( value))
      return( 0.0);

   result = NAN;
   if( JS_ToNumber( ctx, &result, value))
      return( 0.0);
   return( isnan( result) ? 0.0 : result);
}


int   mulle_js_tag_of_object( JSContext *ctx, JSValue value)
{
   JSValue   tag;

   // anything that is not one of our "void *" objects is not ours: a number, a
   // string, or an Objective-C object wrapped in the "id" class
   if( JS_GetClassID( ctx, value) != MULLE_JS_VOIDPTR_USERDATA_CLASS)
      return( 0);

   tag = JS_GetPropertyStr( ctx, value, MULLE_JS_CANVAS_TAG_KEY);
   if( JS_IsException( tag) || JS_IsUndefined( tag) || JS_IsNull( tag))
      return( 0);

   return( mulle_js_int_argument( ctx, 1, &tag, 0));
}


/*
 * Calling into JavaScript
 *
 * The values are pushed only after JS_StackCheck(), which may run the GC and
 * move them: until that point they are the caller's GCRefs.
 */
JSValue   mulle_js_call2( JSContext *ctx,
                          JSValue function,
                          JSValue this_object,
                          JSValue argument1,
                          JSValue argument2)
{
   if( JS_StackCheck( ctx, 4))
      return( JS_EXCEPTION);

   JS_PushArg( ctx, argument2);   // pushed last to first
   JS_PushArg( ctx, argument1);
   JS_PushArg( ctx, function);
   JS_PushArg( ctx, this_object);
   return( JS_Call( ctx, 2));
}


JSValue   mulle_js_call3( JSContext *ctx,
                          JSValue function,
                          JSValue this_object,
                          JSValue argument1,
                          JSValue argument2,
                          JSValue argument3)
{
   if( JS_StackCheck( ctx, 5))
      return( JS_EXCEPTION);

   JS_PushArg( ctx, argument3);
   JS_PushArg( ctx, argument2);
   JS_PushArg( ctx, argument1);
   JS_PushArg( ctx, function);
   JS_PushArg( ctx, this_object);
   return( JS_Call( ctx, 3));
}


JSValue   mulle_js_lookup_global( JSContext *ctx, char *name)
{
   return( JS_GetPropertyStr( ctx, JS_GetGlobalObject( ctx), name));
}


JSValue   mulle_js_type_error( JSContext *ctx, char *format, ...)
{
   va_list   args;
   char      buf[ 256];

   va_start( args, format);
   vsnprintf( buf, sizeof( buf), format, args);
   va_end( args);

   return( JS_ThrowTypeError( ctx, "%s", buf));
}


/*
 * The prototypes
 *
 * One per tag, made on first use, hung off the global "mulle_canvas" object so
 * that the engine keeps them alive and so that a second call in the same
 * context finds the ones the first call made. That global is also the marker
 * that says "this context already has a canvas"; it is not a name a script
 * would pick, and it exists exactly once per context.
 */
static char   *mulle_js_tag_name( int tag)
{
   switch( tag)
   {
   case MULLE_JS_CANVAS_TAG_CONTEXT : return( "context");
   case MULLE_JS_CANVAS_TAG_PAINT   : return( "paint");
   case MULLE_JS_CANVAS_TAG_COLOR   : return( "color");
   case MULLE_JS_CANVAS_TAG_IMAGE   : return( "image");
   case MULLE_JS_CANVAS_TAG_POINT   : return( "point");
   case MULLE_JS_CANVAS_TAG_PATH    : return( "path");
   }
   return( NULL);
}


static JSValue   mulle_js_canvas_globals( JSContext *ctx)
{
   JSGCRef   globals_ref;
   JSValue   globals;

   JS_AddGCRef( ctx, &globals_ref);

   globals_ref.val = mulle_js_lookup_global( ctx, MULLE_JS_CANVAS_GLOBAL_KEY);
   if( JS_GetClassID( ctx, globals_ref.val) < 0)   // undefined, or an exception
   {
      globals_ref.val = JS_NewObject( ctx);
      if( ! JS_IsException( globals_ref.val))
         JS_SetPropertyStr( ctx, JS_GetGlobalObject( ctx),
                            MULLE_JS_CANVAS_GLOBAL_KEY, globals_ref.val);
   }

   globals = globals_ref.val;
   JS_DeleteGCRef( ctx, &globals_ref);
   return( globals);
}


JSValue   mulle_js_prototype_for_tag( JSContext *ctx, int tag)
{
   char      *name;
   JSGCRef   globals_ref;
   JSGCRef   proto_ref;
   JSValue   proto;

   name = mulle_js_tag_name( tag);
   assert( name);

   JS_AddGCRef( ctx, &globals_ref);
   JS_AddGCRef( ctx, &proto_ref);

   globals_ref.val = mulle_js_canvas_globals( ctx);
   if( JS_IsException( globals_ref.val))
   {
      JS_DeleteGCRef( ctx, &proto_ref);
      JS_DeleteGCRef( ctx, &globals_ref);
      return( JS_EXCEPTION);
   }

   proto_ref.val = JS_GetPropertyStr( ctx, globals_ref.val, name);
   if( JS_GetClassID( ctx, proto_ref.val) < 0)
   {
      proto_ref.val = JS_NewObject( ctx);
      if( ! JS_IsException( proto_ref.val))
         JS_SetPropertyStr( ctx, globals_ref.val, name, proto_ref.val);
   }

   proto = proto_ref.val;
   JS_DeleteGCRef( ctx, &proto_ref);
   JS_DeleteGCRef( ctx, &globals_ref);
   return( proto);
}


JSValue   mulle_js_new_tagged_object( JSContext *ctx, int tag)
{
   JSGCRef   object_ref;
   JSGCRef   proto_ref;
   JSGCRef   class_ref;
   JSGCRef   function_ref;
   JSValue   object;

   JS_AddGCRef( ctx, &object_ref);
   JS_AddGCRef( ctx, &proto_ref);
   JS_AddGCRef( ctx, &class_ref);
   JS_AddGCRef( ctx, &function_ref);

   object_ref.val = JS_NewObjectClassUser( ctx, MULLE_JS_VOIDPTR_USERDATA_CLASS, 0);
   if( ! JS_IsException( object_ref.val))
   {
      mulle_js_set_number_property( ctx, object_ref.val,
                                    MULLE_JS_CANVAS_TAG_KEY, (double) tag);

      proto_ref.val = mulle_js_prototype_for_tag( ctx, tag);
      if( ! JS_IsException( proto_ref.val))
      {
         class_ref.val    = mulle_js_lookup_global( ctx, "Object");
         function_ref.val = JS_GetPropertyStr( ctx, class_ref.val, "setPrototypeOf");
         if( ! JS_IsException( function_ref.val))
            mulle_js_call2( ctx, function_ref.val, class_ref.val,
                            object_ref.val, proto_ref.val);
      }
   }

   object = object_ref.val;
   JS_DeleteGCRef( ctx, &function_ref);
   JS_DeleteGCRef( ctx, &class_ref);
   JS_DeleteGCRef( ctx, &proto_ref);
   JS_DeleteGCRef( ctx, &object_ref);
   return( object);
}


/*
 * Registration
 *
 * A table entry is named "prefix_something", and the property is "something":
 * the prefix carries the type so that the C name says what it is, while the
 * script sees the plain name, exactly as the mujs tables did.
 */
static char   *mulle_js_table_key( struct mulle_js_function_table *entry)
{
   char   *s;

   s = strrchr( entry->name, '_');
   return( s ? s + 1 : entry->name);
}


void   mulle_js_define_functions( JSContext *ctx,
                                  JSValue object,
                                  struct mulle_js_function_table *table)
{
   struct mulle_js_function_table   *p;
   JSGCRef                          object_ref;
   JSGCRef                          function_ref;

   JS_AddGCRef( ctx, &object_ref);
   JS_AddGCRef( ctx, &function_ref);
   object_ref.val = object;

   for( p = table; p->name; ++p)
   {
      function_ref.val = JS_NewCFunction( ctx, p->f, mulle_js_table_key( p),
                                          p->n_args);
      if( JS_IsException( function_ref.val))
         break;

      JS_SetPropertyStr( ctx, object_ref.val, mulle_js_table_key( p),
                         function_ref.val);
   }

   JS_DeleteGCRef( ctx, &function_ref);
   JS_DeleteGCRef( ctx, &object_ref);
}


void   mulle_js_define_global_function( JSContext *ctx,
                                        JSCFunction *func,
                                        char *name,
                                        int n_args)
{
   JSGCRef   function_ref;

   JS_AddGCRef( ctx, &function_ref);

   function_ref.val = JS_NewCFunction( ctx, func, name, n_args);
   if( ! JS_IsException( function_ref.val))
      JS_SetPropertyStr( ctx, JS_GetGlobalObject( ctx), name, function_ref.val);

   JS_DeleteGCRef( ctx, &function_ref);
}


void   mulle_js_define_global_functions( JSContext *ctx,
                                         struct mulle_js_function_table *table)
{
   struct mulle_js_function_table   *p;

   for( p = table; p->name; ++p)
      mulle_js_define_global_function( ctx, p->f, p->name, p->n_args);
}


void   mulle_js_define_global_number( JSContext *ctx, double value, char *name)
{
   JSGCRef   value_ref;

   JS_AddGCRef( ctx, &value_ref);

   value_ref.val = JS_NewFloat64( ctx, value);
   if( ! JS_IsException( value_ref.val))
      JS_SetPropertyStr( ctx, JS_GetGlobalObject( ctx), name, value_ref.val);

   JS_DeleteGCRef( ctx, &value_ref);
}


/*
 * A property accessor, which is what the canvas has instead of the userdata
 * interceptor mujs gave it.
 *
 * Object.defineProperty() is in the standard library, so the accessor is made
 * the way a script would make it:
 *
 *    Object.defineProperty( object, key,
 *                           { get: getter, set: setter, configurable: true })
 *
 * The descriptor has to name the accessors as properties of a fresh object,
 * hence the object. `configurable` is set so that a second installation
 * replaces the first instead of failing, which makes the init idempotent.
 * Either accessor may be NULL, but normally both are present.
 */
void   mulle_js_define_accessor( JSContext *ctx,
                                 JSValue object,
                                 char *key,
                                 JSCFunction *getter,
                                 JSCFunction *setter)
{
   JSGCRef   object_ref;
   JSGCRef   key_ref;
   JSGCRef   descriptor_ref;
   JSGCRef   getter_ref;
   JSGCRef   setter_ref;
   JSGCRef   class_ref;
   JSGCRef   function_ref;

   JS_AddGCRef( ctx, &object_ref);
   JS_AddGCRef( ctx, &key_ref);
   JS_AddGCRef( ctx, &descriptor_ref);
   JS_AddGCRef( ctx, &getter_ref);
   JS_AddGCRef( ctx, &setter_ref);
   JS_AddGCRef( ctx, &class_ref);
   JS_AddGCRef( ctx, &function_ref);

   object_ref.val = object;

   key_ref.val = JS_NewString( ctx, key);
   if( JS_IsException( key_ref.val))
      goto done;

   getter_ref.val = JS_UNDEFINED;
   if( getter)
   {
      getter_ref.val = JS_NewCFunction( ctx, getter, key, 0);
      if( JS_IsException( getter_ref.val))
         goto done;
   }

   setter_ref.val = JS_UNDEFINED;
   if( setter)
   {
      setter_ref.val = JS_NewCFunction( ctx, setter, key, 1);
      if( JS_IsException( setter_ref.val))
         goto done;
   }

   descriptor_ref.val = JS_NewObject( ctx);
   if( JS_IsException( descriptor_ref.val))
      goto done;
   if( getter)
      JS_SetPropertyStr( ctx, descriptor_ref.val, "get", getter_ref.val);
   if( setter)
      JS_SetPropertyStr( ctx, descriptor_ref.val, "set", setter_ref.val);
   JS_SetPropertyStr( ctx, descriptor_ref.val, "configurable", JS_NewBool( 1));

   class_ref.val    = mulle_js_lookup_global( ctx, "Object");
   function_ref.val = JS_GetPropertyStr( ctx, class_ref.val, "defineProperty");
   if( JS_IsException( function_ref.val))
      goto done;

   mulle_js_call3( ctx, function_ref.val, class_ref.val,
                   object_ref.val, key_ref.val, descriptor_ref.val);

done:
   JS_DeleteGCRef( ctx, &function_ref);
   JS_DeleteGCRef( ctx, &class_ref);
   JS_DeleteGCRef( ctx, &setter_ref);
   JS_DeleteGCRef( ctx, &getter_ref);
   JS_DeleteGCRef( ctx, &descriptor_ref);
   JS_DeleteGCRef( ctx, &key_ref);
   JS_DeleteGCRef( ctx, &object_ref);
}
