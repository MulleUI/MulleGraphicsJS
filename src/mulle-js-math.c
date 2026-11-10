//
//  mulle-js-math.c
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

#include "mulle-js-math.h"

#include "mulle-js-private.h"

#include "include-private.h"

#include <math.h>
#include <string.h>
#include <stdlib.h>
#include <assert.h>
#include <stdint.h>
#include <time.h>


/*
 * Math
 *
 * mquickjs's standard library has a Math of its own, but not all of it: the
 * functions here are added to whatever Math is there, which fills the gaps
 * (hypot, cbrt, the inverse hyperbolics, log1p, expm1, ...) and leaves the ones
 * the engine has with two implementations that agree.
 */
#define define_math_function_1( functionname)                        \
static JSValue   Math_prototype_ ## functionname( JSContext *ctx,    \
                                                  JSValue *this_val, \
                                                  int argc,          \
                                                  JSValue *argv)     \
{                                                                    \
   double   value;                                                   \
   double   result;                                                  \
                                                                     \
   value  = mulle_js_number_argument( ctx, argc, argv, 0);            \
   result = functionname( value);                                    \
                                                                     \
   return( JS_NewFloat64( ctx, result));                             \
}


static JSValue   Math_prototype_abs( JSContext *ctx, JSValue *this_val, int argc, JSValue *argv)
{
   double   value;
   double   result;

   value  = mulle_js_number_argument( ctx, argc, argv, 0);
   result = (double) fabs( value);

   return( JS_NewFloat64( ctx, result));
}


static JSValue   Math_prototype_fround( JSContext *ctx, JSValue *this_val, int argc, JSValue *argv)
{
   double   value;
   double   result;

   value  = mulle_js_number_argument( ctx, argc, argv, 0);
   result = (float) value;

   return( JS_NewFloat64( ctx, result));
}


/*
 * Math.random runs a generator of its own instead of rand(), so that a seed
 * can be pinned and the sequence is the same on every platform. xorshift64*
 * is plenty for demo variety and much easier to reproduce than whatever the
 * C library of the day does behind rand().
 */
static unsigned long long   randomState;
static int                  randomStateIsSeeded;


// xorshift can never leave 0, so a 0 seed stands in for this instead of being
// rejected: --seed 0 is then a seed like any other.
#define RANDOM_ZERO_SEED  0x9E3779B97F4A7C15ULL


void   mulle_js_set_random_seed( unsigned long long seed)
{
   randomState         = seed ? seed : RANDOM_ZERO_SEED;
   randomStateIsSeeded = 1;
}


//
// Wall clock mixed with an address, so that two runs that were never seeded
// still differ. Without this, an unseeded run would repeat the sequence of
// the run before it, because the seed is a constant at startup.
//
static unsigned long long   defaultRandomSeed( void)
{
   struct timespec   ts;

   clock_gettime( CLOCK_REALTIME, &ts);
   return( (unsigned long long) ts.tv_sec * 1000000007ULL ^
           (unsigned long long) ts.tv_nsec ^
           (unsigned long long) (uintptr_t) &randomState);
}


static unsigned long long   nextRandom( void)
{
   unsigned long long   x;

   if( ! randomStateIsSeeded)
      mulle_js_set_random_seed( defaultRandomSeed());

   x  = randomState;
   x ^= x >> 12;
   x ^= x << 25;
   x ^= x >> 27;
   randomState = x;

   return( x * 0x2545F4914F6CDD1DULL);
}


//
// The top 53 bits are exactly the mantissa of a double, so the result is
// uniform in [0, 1) and, unlike a division by RAND_MAX + 1, can never be 1.
//
static JSValue   Math_prototype_random( JSContext *ctx, JSValue *this_val, int argc, JSValue *argv)
{
   double   result;

   result = (double) (nextRandom() >> 11) * (1.0 / 9007199254740992.0);

   return( JS_NewFloat64( ctx, result));
}


static JSValue   Math_prototype_sign( JSContext *ctx, JSValue *this_val, int argc, JSValue *argv)
{
   double   value;
   double   result;

   value  = mulle_js_number_argument( ctx, argc, argv, 0);
   result = (value < 0.0)
                  ? -1.0
                  : (value > 0.0) ? 1.0 : 0.0;

   return( JS_NewFloat64( ctx, result));
}


static JSValue   Math_prototype_clz32( JSContext *ctx, JSValue *this_val, int argc, JSValue *argv)
{
   double   result;

#if __has_builtin(__builtin_clz)
   result = __builtin_clz( mulle_js_int_argument( ctx, argc, argv, 0));
#else
   abort();
#endif

   return( JS_NewFloat64( ctx, result));
}



#define define_math_function_2( functionname)                        \
static JSValue   Math_prototype_ ## functionname( JSContext *ctx,    \
                                                  JSValue *this_val, \
                                                  int argc,          \
                                                  JSValue *argv)     \
{                                                                    \
   double   x;                                                       \
   double   y;                                                       \
   double   result;                                                  \
                                                                     \
   x      = mulle_js_number_argument( ctx, argc, argv, 0);            \
   y      = mulle_js_number_argument( ctx, argc, argv, 1);            \
   result = functionname( x, y);                                     \
                                                                     \
   return( JS_NewFloat64( ctx, result));                             \
}

static JSValue   Math_prototype_imul( JSContext *ctx, JSValue *this_val, int argc, JSValue *argv)
{
   int32_t  x;
   int32_t  y;
   double   result;

   x      = mulle_js_int_argument( ctx, argc, argv, 0);
   y      = mulle_js_int_argument( ctx, argc, argv, 1);
   result = x * y;

   return( JS_NewFloat64( ctx, result));
}


static JSValue   Math_prototype_max( JSContext *ctx, JSValue *this_val, int argc, JSValue *argv)
{
   double  x;
   double  y;
   double  result;

   x      = mulle_js_number_argument( ctx, argc, argv, 0);
   y      = mulle_js_number_argument( ctx, argc, argv, 1);
   result = x > y ? x : y;

   return( JS_NewFloat64( ctx, result));
}


static JSValue   Math_prototype_min( JSContext *ctx, JSValue *this_val, int argc, JSValue *argv)
{
   double   x;
   double   y;
   double   result;

   x      = mulle_js_number_argument( ctx, argc, argv, 0);
   y      = mulle_js_number_argument( ctx, argc, argv, 1);
   result = x < y ? x : y;

   return( JS_NewFloat64( ctx, result));
}


define_math_function_1( acos)
define_math_function_1( acosh)
define_math_function_1( asin)
define_math_function_1( asinh)
define_math_function_1( atan)
define_math_function_2( atan2)
define_math_function_1( atanh)
define_math_function_1( cbrt)
define_math_function_1( ceil)
define_math_function_1( cos)
define_math_function_1( cosh)
define_math_function_1( exp)
define_math_function_1( expm1)
define_math_function_1( floor)
define_math_function_2( hypot)
define_math_function_1( log)
define_math_function_1( log10)
define_math_function_1( log1p)
define_math_function_1( log2)
define_math_function_2( pow)
define_math_function_1( round)
define_math_function_1( sin)
define_math_function_1( sinh)
define_math_function_1( sqrt)
define_math_function_1( tan)
define_math_function_1( tanh)
define_math_function_1( trunc)


static struct mulle_js_function_table  Math_function_table[] =
{
   mulle_js_define_global( Math_prototype_abs, 1),
   mulle_js_define_global( Math_prototype_acos, 1),
   mulle_js_define_global( Math_prototype_acosh, 1),
   mulle_js_define_global( Math_prototype_asin, 1),
   mulle_js_define_global( Math_prototype_asinh, 1),
   mulle_js_define_global( Math_prototype_atan, 1),
   mulle_js_define_global( Math_prototype_atan2, 1),
   mulle_js_define_global( Math_prototype_atanh, 1),
   mulle_js_define_global( Math_prototype_cbrt, 1),
   mulle_js_define_global( Math_prototype_ceil, 1),
   mulle_js_define( Math_prototype_clz32, 1),
   mulle_js_define_global( Math_prototype_cos, 1),
   mulle_js_define_global( Math_prototype_cosh, 1),
   mulle_js_define_global( Math_prototype_exp, 1),
   mulle_js_define_global( Math_prototype_expm1, 1),
   mulle_js_define_global( Math_prototype_floor, 1),
   mulle_js_define( Math_prototype_fround, 1),
   mulle_js_define_global( Math_prototype_hypot, 1),
   mulle_js_define( Math_prototype_imul, 1),
   mulle_js_define_global( Math_prototype_log, 1),
   mulle_js_define_global( Math_prototype_log10, 1),
   mulle_js_define_global( Math_prototype_log1p, 1),
   mulle_js_define_global( Math_prototype_log2, 1),
   mulle_js_define_global( Math_prototype_max, 2),
   mulle_js_define_global( Math_prototype_min, 2),
   mulle_js_define_global( Math_prototype_pow, 2),
   mulle_js_define_global( Math_prototype_random, 1),
   mulle_js_define_global( Math_prototype_round, 1),
   mulle_js_define( Math_prototype_sign, 1),
   mulle_js_define_global( Math_prototype_sin, 1),
   mulle_js_define_global( Math_prototype_sinh, 1),
   mulle_js_define_global( Math_prototype_sqrt, 1),
   mulle_js_define_global( Math_prototype_tan, 1),
   mulle_js_define_global( Math_prototype_tanh, 1),
   mulle_js_define_global( Math_prototype_trunc, 1),
   { NULL, 0 }
};


/*
 * The Math object, which the standard library already made. Created only if
 * some other standard library did not, so that this unit does not depend on
 * which one MulleJS was built with.
 */
static JSValue   mulle_js_math_object( JSContext *ctx)
{
   JSGCRef   math_ref;

   JS_AddGCRef( ctx, &math_ref);

   math_ref.val = mulle_js_lookup_global( ctx, "Math");
   if( JS_GetClassID( ctx, math_ref.val) < 0)
   {
      math_ref.val = JS_NewObject( ctx);
      if( ! JS_IsException( math_ref.val))
         JS_SetPropertyStr( ctx, JS_GetGlobalObject( ctx), "Math", math_ref.val);
   }

   {
      JSValue   math;

      math = math_ref.val;
      JS_DeleteGCRef( ctx, &math_ref);
      return( math);
   }
}


void  mulle_js_init_javascript_math( JSContext *ctx)
{
   JSGCRef   math_ref;

   JS_AddGCRef( ctx, &math_ref);

   math_ref.val = mulle_js_math_object( ctx);
   if( ! JS_IsException( math_ref.val))
   {
      mulle_js_define_functions( ctx, math_ref.val, Math_function_table);

      mulle_js_set_number_property( ctx, math_ref.val, "E", M_E);
      mulle_js_set_number_property( ctx, math_ref.val, "LN10", M_LN10);
      mulle_js_set_number_property( ctx, math_ref.val, "LN2", M_LN2);
      mulle_js_set_number_property( ctx, math_ref.val, "LOG10E", M_LOG10E);
      mulle_js_set_number_property( ctx, math_ref.val, "PI", M_PI);
      mulle_js_set_number_property( ctx, math_ref.val, "SQRT1_2", M_SQRT1_2);
      mulle_js_set_number_property( ctx, math_ref.val, "SQRT_2", M_SQRT2);
   }

   JS_DeleteGCRef( ctx, &math_ref);
}


void  mulle_js_init_c_math( JSContext *ctx)
{
   struct mulle_js_function_table   *p;

   for( p = Math_function_table; p->name; ++p)
   {
      if( ! p->is_global)
         continue;

      mulle_js_define_global_function( ctx, p->f, p->name, p->n_args);
   }

   mulle_js_define_global_number( ctx, M_E, "M_E");
   mulle_js_define_global_number( ctx, M_LN10, "M_LN10");
   mulle_js_define_global_number( ctx, M_LN2, "M_LN2");
   mulle_js_define_global_number( ctx, M_LOG10E, "M_LOG10E");
   mulle_js_define_global_number( ctx, M_PI, "M_PI");
   mulle_js_define_global_number( ctx, M_SQRT1_2, "M_SQRT1_2");
   mulle_js_define_global_number( ctx, M_SQRT2, "M_SQRT_2");
}
