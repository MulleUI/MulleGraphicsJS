//
//  mulle-js-math.h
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
#ifndef mulle_js_math_h__
#define mulle_js_math_h__

#include "include.h"

/*
 * add Math package (Math.cos, Math.PI) to the context
 */
MULLE_GRAPHICS_JS_GLOBAL
void  mulle_js_init_javascript_math( JSContext *ctx);

/*
 * add C global functions and constants like "cos", "M_PI" to the context
 */
MULLE_GRAPHICS_JS_GLOBAL
void  mulle_js_init_c_math( JSContext *ctx);

/*
 * Seed Math.random. The same seed gives the same sequence, on every platform,
 * which is what a reproducible demo needs. Never seeding is not an error: the
 * first Math.random call then seeds from the clock, so two runs differ.
 *
 * One sequence per process, not per context.
 */
MULLE_GRAPHICS_JS_GLOBAL
void  mulle_js_set_random_seed( unsigned long long seed);

#endif
