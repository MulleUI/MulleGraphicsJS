#import <MulleUICore/MulleUICore.h>
#import <MulleGraphicsJS/MulleGraphicsJS.h>


@interface JSLayer : CALayer
{
}
@property( assign) CGPoint   mouseLocation;

@end


@implementation JSLayer

- (void) print:(double) x
{
   fprintf( stderr, "JS: %.2f\n", x);
}

- (void) printString:(NSString *) s
{
   fprintf( stderr, "JS: %s\n", [s UTF8String]);
}


- (void) drawInContext:(CGContext *) context
{
   CGRect              canvas;
   MulleJS             *js;
   struct NVGcontext   *nvg;

   [super drawInContext:context];

   nvg     = CGContextGetNVGContext( context);
   // clip javascript drawing
   canvas  = [self canvas];
   @autoreleasepool
   {
      [context fontWithNameCString:"sans"];   // make this font available for JS
                                              // for "free"
      js = [MulleJS object];
      [js setObject:@(canvas.size.width)
             forKey:@"width"];
      [js setObject:@(canvas.size.height)
             forKey:@"height"];
      [js setObject:[NSValue valueWithPointer:nvg]
             forKey:@"nvgContext"];
      [js setObject:self
             forKey:@"CALayer"];
      [js setObject:@(_mouseLocation.x)
             forKey:@"mousePointX"];
      [js setObject:@(_mouseLocation.y)
             forKey:@"mousePointY"];
      [js runScriptFileCString:"rounded-rectangles.js"];
   }
}

@end


@interface JSView : UIView
@end


@implementation JSView

+ (Class) layerClass
{
   return( [JSLayer class]);
}

- (void) willRenderWithAbsoluteTime:(CAAbsoluteTime) time
{
   UIWindow   *window;
   JSLayer    *layer;
   CGPoint    point;
   CGPoint    point2;

   window = [self window];
   layer  = (JSLayer *) [self layer];

   // may have to translate to view
   point  = [window convertPoint:[window mouseLocation]
                          toView:self];
   point2 = [self convertPoint:point
                       toLayer:layer];
//   fprintf( stderr, "%s -> %s -> %s\n",
//                  CGPointCStringDescription( [window mouseLocation]),
//                  CGPointCStringDescription( point),
//                  CGPointCStringDescription( point2));
   [layer setMouseLocation:point2];
}

@end


static void   setupSceneInView( UIView *contentPlane)
{
   UIView   *view;
   CGRect   frame;
   JSLayer  *layer;

   frame = [contentPlane contentRect];
   frame = UIEdgeInsetsInsetRect( frame, UIEdgeInsetsMake( 10, 10, 10, 10));

   view  = [JSView viewWithFrame:frame];
   [view setBackgroundColor:CGColorMakeRGBA( 1.0, 1.0, 1.0, 1.0)];
   [contentPlane addSubview:view];

   [[view window] addToDelegateViews:view];  // now window is available after being added to contentPlane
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

