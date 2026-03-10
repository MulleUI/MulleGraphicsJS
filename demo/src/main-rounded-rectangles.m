#import "import.h"
#import <MulleGraphicsJS/MulleGraphicsJS.h>
#import <MulleCA/CALayer+DebugPrivate.h>


@interface JSLayer : CGGraphicsLayer

@property( assign) char  *javaScriptFileUTF8String;

@end



@implementation JSLayer

- (void) dealloc
{
   MulleObjCObjectSetDuplicatedUTF8String( self, &_javaScriptFileUTF8String, NULL);
   [super dealloc];
}


// fontNameUTF8String ?
- (void) setJavaScriptFileUTF8String:(char *) s
{
   MulleObjCObjectSetDuplicatedUTF8String( self, &_javaScriptFileUTF8String, s);
}



- (BOOL) drawInContext:(CGContext *) context
{
   MulleJS             *js;
   struct NVGcontext   *nvg;

   CALayerLog( "%#@", context);

   if( ! [super drawInContext:context])
      return( NO);

   if( ! _javaScriptFileUTF8String)
      return( YES);

   nvg = CGContextGetNVGContext( context);
   // clip javascript drawing
   @autoreleasepool
   {
      js = [MulleJS instance];
      [js setObject:[NSValue valueWithPointer:nvg]
             forKey:@"nvgContext"];
      [js setObject:context
             forKey:@"CGContext"];
      [js runScriptFileUTF8String:_javaScriptFileUTF8String];
   }
   return( YES);
}

@end


@interface JSView : UIView
@end


@implementation JSView

+ (Class) layerClass
{
   return( [JSLayer class]);
}

@end


@interface JSView( JSLayerForward)

@property( assign) char  *javaScriptFileUTF8String;

@end



static void   setupSceneInView( UIView *contentView, char * script)
{
   JSView   *view;
   CGRect   frame;
   JSLayer  *layer;

   frame = [contentView contentRect];
   frame = UIEdgeInsetsInsetRect( frame, UIEdgeInsetsMake( 10, 10, 10, 10));

   view  = [JSView viewWithFrame:frame];
   [view setJavaScriptFileUTF8String:script];
   [view setBackgroundColor:CGColorMakeWithRGBA( 1.0, 1.0, 1.0, 1.0)];
   [contentView addSubview:view];
}


int   main( int argc, char *argv[])
{
   UIWindow        *window;
   UIApplication   *app;
   NSUInteger      styleMask;
   char            *script = "rounded-rectangles.js";

   if( argc == 2)
      script = argv[ 1];

   app = [UIApplication sharedInstance];
   {
      styleMask = UIWindowStyleMaskDefault;
      styleMask = UIWindowStyleMaskBySetting( styleMask, UIWindowStyleMousePolling, YES);

      window = [UIWindow windowWithFrame:CGRectMake( 0.0, 0.0, 800.0, 600.0)
                         titleUTF8String:"Demo"
                               styleMask:styleMask];
      assert( window);

      [window setBackgroundColor:CGColorMakeWithRGBA( 0.33, 0.33, 0.33, 1.0)];

      setupSceneInView( [window contentView], script);
      // [window setFrameRateHz:60.0];
      [app addWindow:window];
   }
   return( [app runApp]);
}

