//
// Copyright (c) 2020 Nat!, Mulle kybernetiK
//
// prefer a local MulleJS over one in import.h
#ifdef __has_include
# if __has_include( "MulleJS.h")
#  import "MulleJS.h"
# endif
#endif

// we want "import.h" always anyway
#import "import.h"



// Currently we can push only NSValues down to JavaScript and some exceptions
// The exceptions are hardcoded currently :(
//
// 'nvgContext'
// 'CGContext'
// 'background'
// 
@interface MulleJS( MulleUI)

- (void) uiPushValue:(id) value
              forKey:(NSString *) key;
@end
