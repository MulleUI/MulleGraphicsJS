#import <MulleUICore/MulleUICore.h>
#import <MulleGraphicsJS/MulleGraphicsJS.h>


@interface JSLayer : CALayer
@end


@implementation JSLayer

- (void) drawInContext:(CGContext *) context
{
   CGRect              canvas;
   MulleJS             *js;
   struct NVGcontext   *nvg;

   [super drawInContext:context];

   nvg     = CGContextGetNVGContext( context);
   // clip javascript drawing
   canvas = [self canvas];

   @autoreleasepool
   {
      [context fontWithNameUTF8String:"sans"];   // make this font available for JS
                                              // for "free"
      js = [MulleJS object];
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

      [js runScriptFileCString:"demo.js"];
   }
}

@end



static void   setupSceneInView( UIView *contentPlane)
{
   UIView   *view;
   CGRect   frame;
   JSLayer  *layer;

   frame = [contentPlane contentRect];
   frame = UIEdgeInsetsInsetRect( frame, UIEdgeInsetsMake( 10, 10, 10, 10));

   layer = [JSLayer layerWithFrame:frame];
   view  = [UIView viewWithLayer:layer];
   [view setBackgroundColor:CGColorMakeRGBA( 1.0, 1.0, 1.0, 1.0)];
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

      [window setBackgroundColor:CGColorMakeRGBA( 0.33, 0.33, 0.33, 1.0)];

      setupSceneInView( [window contentPlane]);

      [app addWindow:window];
      [window renderLoop];
   }
   return( [app terminate]);
}

