//
// Copyright (c) 2020 Nat!, Mulle kybernetiK
//
#import "MulleJS+Layout.h"

#import "import-private.h"

#include "mulle-js-layout.h"


@implementation MulleJS ( Layout)

- (void) includeJavaScript
{
   mulle_js_init_layout( self->_state);
}

@end
