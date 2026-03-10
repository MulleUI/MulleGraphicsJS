#import "import.h"
#import <MulleGraphicsJS/MulleGraphicsJS.h>


@interface JSLayer : CGGraphicsLayer
@end


@implementation JSLayer

- (BOOL) drawInContext:(CGContext *) context
{
   CGRect              canvas;
   MulleJS             *js;
   struct NVGcontext   *nvg;

   if( ! [super drawInContext:context])
      return( NO);

   nvg    = CGContextGetNVGContext( context);
   // clip javascript drawing
   canvas = [self canvas];

   @autoreleasepool
   {
      [context fontWithNameUTF8String:"sans"];   // make this font available for JS
                                              // for "free"
      js = [MulleJS instance];
      [js setObject:self
             forKey:@"CALayer"];
      [js setObject:context
             forKey:@"CGContext"];
      [js setObject:[NSValue valueWithPointer:nvg]
             forKey:@"nvgContext"];
      [js setObject:@(canvas.size.width)
             forKey:@"width"];
      [js setObject:@(canvas.size.height)
             forKey:@"height"];

      [js runScriptFileUTF8String:"demo.js"];
   }
   return( YES);
}

@end


static void   setupSceneInView( UIView *contentPlane)
{
   UIView    *view;
   CGRect    frame;
   JSLayer   *layer;

   frame = [contentPlane contentRect];
   frame = UIEdgeInsetsInsetRect( frame, UIEdgeInsetsMake( 10, 10, 10, 10));

   layer = [JSLayer layerWithFrame:frame];
   view  = [UIView viewWithLayer:layer];
   [view setBackgroundColor:CGColorMakeWithRGBA( 1.0, 1.0, 1.0, 1.0)];
   [contentPlane addSubview:view];
}


int   main( int argc, char *argv[])
{
   UIWindow        *window;
   UIApplication   *app;

   app = [UIApplication sharedInstance];
   {
      window = [UIWindow windowWithFrame:CGRectMake( 0.0, 0.0, 800.0, 600.0)];
      assert( window);

      [window setBackgroundColor:CGColorMakeWithRGBA( 0.33, 0.33, 0.33, 1.0)];

      setupSceneInView( [window contentView]);
      [window setFrameRateHz:30.0];
      [app addWindow:window];
   }
   return( [app runApp]);
}
