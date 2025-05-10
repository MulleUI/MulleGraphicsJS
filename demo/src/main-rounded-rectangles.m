#import "import.h"
#import <MulleGraphicsJS/MulleGraphicsJS.h>
#import <MulleCA/CALayer+DebugPrivate.h>


@interface JSLayer : CGGraphicsLayer
@end



@implementation JSLayer

- (BOOL) drawInContext:(CGContext *) context
{
   MulleJS             *js;
   struct NVGcontext   *nvg;

   CALayerLog( "%#@", context);

   if( ! [super drawInContext:context])
      return( NO);

   nvg = CGContextGetNVGContext( context);
   // clip javascript drawing
   @autoreleasepool
   {
      js = [MulleJS object];
      [js setObject:[NSValue valueWithPointer:nvg]
             forKey:@"nvgContext"];
      [js setObject:context
             forKey:@"CGContext"];
      [js runScriptFileUTF8String:"rounded-rectangles.js"];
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


static void   setupSceneInView( UIView *contentView)
{
   UIView   *view;
   CGRect   frame;
   JSLayer  *layer;

   frame = [contentView contentRect];
   frame = UIEdgeInsetsInsetRect( frame, UIEdgeInsetsMake( 10, 10, 10, 10));

   view  = [JSView viewWithFrame:frame];
   [view setBackgroundColor:CGColorMakeWithRGBA( 1.0, 1.0, 1.0, 1.0)];
   [contentView addSubview:view];

   [[view window] addToLayoutDelegates:view];  // now window is available after being added to contentView
}


int   main( int argc, char *argv[])
{
   UIWindow        *window;
   UIApplication   *app;
   NSUInteger      styleMask;

   app = [UIApplication sharedInstance];
   {
      styleMask = UIWindowStyleMaskDefault;
      styleMask = UIWindowsStyleMaskBySetting( styleMask, UIWindowStyleMousePolling, YES);

      window = [UIWindow windowWithFrame:CGRectMake( 0.0, 0.0, 800.0, 600.0)
                         titleUTF8String:"Demo"
                               styleMask:styleMask];
      assert( window);

      [window setBackgroundColor:CGColorMakeWithRGBA( 0.33, 0.33, 0.33, 1.0)];

      setupSceneInView( [window contentView]);
      [window setFrameRateHz:60.0];
      [app addWindow:window];
   }
   return( [app runApp]);
}

