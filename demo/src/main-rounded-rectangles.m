#import "import.h"
#import <MulleGraphicsJS/MulleGraphicsJS.h>


@interface JSLayer : CGGraphicsLayer
{
}
@property( assign) CGPoint   mouseLocation;

@end


@implementation JSLayer

- (void) print:(double) x
{
   mulle_fprintf( stderr, "JS: %.2f\n", x);
}

- (void) printString:(NSString *) s
{
   mulle_fprintf( stderr, "JS: %@\n", s);
}


- (BOOL) drawInContext:(CGContext *) context
{
   CGRect              canvas;
   MulleJS             *js;
   struct NVGcontext   *nvg;

   if( ! [super drawInContext:context])
      return( NO);

   nvg     = CGContextGetNVGContext( context);
   // clip javascript drawing
   canvas  = [self canvas];
   @autoreleasepool
   {
      [context fontWithNameUTF8String:"sans"];   // make this font available for JS
                                              // for "free"
      js = [MulleJS object];
      [js setObject:@(canvas.size.width)
             forKey:@"width"];
      [js setObject:@(canvas.size.height)
             forKey:@"height"];
      [js setObject:[NSValue valueWithPointer:nvg]
             forKey:@"nvgContext"];
      [js setObject:self
             forKey:@"CGGraphicsLayer"];
      [js setObject:[NSValue valueWithCGPoint:_mouseLocation]
             forKey:@"point"];
      [js setObject:@(_mouseLocation.x)
             forKey:@"mousePointX"];
      [js setObject:@(_mouseLocation.y)
             forKey:@"mousePointY"];
      [js runScriptFileCString:"rounded-rectangles.js"];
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


- (UIWindowDisplayBits) willLayoutWithAbsoluteTime:(mulle_absolutetime_t) time
{
   UIWindow              *window;
   JSLayer               *layer;
   CGPoint               point;
   CGPoint               point2;
   UIWindowDisplayBits   returnBits;

   window = (UIWindow *) [self window];
   layer  = (JSLayer *) [self layer];

   // may have to translate to view
   point  =  [[window view] convertPoint:[window mouseLocation]
                                  toView:self];
   point2 = [self convertPoint:point
                       toLayer:layer];
//   fprintf( stderr, "%s -> %s -> %s\n",
//                  CGPointUTF8String( [window mouseLocation]),
//                  CGPointUTF8String( point),
//                  CGPointUTF8String( point2));
   [layer setMouseLocation:point2];

   returnBits = 0;
   return( returnBits);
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

   app = [UIApplication sharedInstance];
   {
      window = [UIWindow windowWithFrame:CGRectMake( 0.0, 0.0, 800.0, 600.0)];
      assert( window);

      [window setBackgroundColor:CGColorMakeWithRGBA( 0.33, 0.33, 0.33, 1.0)];

      setupSceneInView( [window contentView]);

      [app addWindow:window];
   }
   return( [app runApp]);
}

