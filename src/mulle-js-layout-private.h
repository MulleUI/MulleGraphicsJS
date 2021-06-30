//
// Copyright (c) 2020 Nat!, Mulle kybernetiK
//
#ifndef mulle_js_layout_private_h__
#define mulle_js_layout_private_h__

#define MULLE_JS_CGPOINT_TAG   "CGPoint"


void   mulle_js_push_CGPoint( js_State *J, CGPoint point);

// ugliness...
int   mulle_js_parse_repetition( char *s, int flags);

#endif
