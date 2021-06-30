var vg=$('nvgContext');


var obj = $('CALayer');

// [obj print:1848.48882];

var point;

// the mouseLocation is actually a CGPoint, but MulleJS translates it into
// and array of floats
point = [obj mouseLocation];

var mx, my;

//
// How to push CGPoint and CGRect down to JS
// and back.
//
mx = point[0];
my = point[1];

// point is an array
// js turns arguments into an array
// 
[obj setMouseLocation:point];

var cx, cy;

cx = mx;
cy = my;

//
//   js_newcfunction( J, mulle_js_objc_call, "objc_call", 3);
//   js_setglobal( J, "objc_call");
//
//   js_newcfunction( J, mulle_js_objc_register_selector, "objc_registerSelector", 1);
//   js_setglobal( J, "objc_registerSelector");
//
//   // the general "noob" interface, slow but maps from objc [] quite nicely
//   js_newcfunction( J, mulle_js_objc_eval, "objc", 3);
//   js_setglobal( J, "objc");
//}


// vgBeginPath( vg);
// vgRoundedRect( vg, -12.5, -12.5, 25, 25, 6);
// vgFillColor( vg, MulleColorMakeFromCString( "red"));
// vgFill( vg);

var colors = ['red', 'black', 'blue', 'green'];
var n = 25;

for(var i = 0; i < n; i++) 
{
   nvgSave( vg);
      var scale = (1 - i / n) * 20;

      nvgTranslate( vg, cx, cy);
      nvgScale( vg, scale, scale);

      // rotate
      nvgRotate( vg, (Math.sin( i) / 10) * 7);      

      nvgBeginPath( vg);
      nvgRoundedRect( vg, -12.5, -12.5, 25, 25, 6);
      nvgFillColor( vg, MulleColorMakeFromCString( colors[ i % 4]));
      nvgFill( vg);
   
   nvgRestore( vg);
}

/*
var mousePoint = view.center;
var amount = 25;
var colors = ['red', 'white', 'blue', 'white'];

for (var i = 0; i < amount; i++) {
   var rect = new Rectangle([0, 0], [25, 25]);
   rect.center = mousePoint;
   var path = new Path.Rectangle(rect, 6);
   path.fillColor = colors[i % 4];
   var scale = (1 - i / amount) * 20;
   path.scale(scale);
}

function onMouseMove(event) {
   mousePoint = event.point;
}

var children = project.activeLayer.children;
function onFrame(event) {
   for (var i = 0, l = children.length; i < l; i++) {
      var item = children[i];
      var delta = (mousePoint - item.position) / (i + 5);
      item.rotate(Math.sin((event.count + i) / 10) * 7);
      if (delta.length > 0.1)
         item.position += delta;
   }
}
*/
