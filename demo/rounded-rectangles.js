var vg=$('nvgContext');
var context=$('CGContext');



/**
 * Converts a 4x2 bytemap to a Unicode Braille character
 * @param {Array<Array<number>>} map - 4x2 array representing Braille dots
 * @returns {number} - Unicode code point for the Braille pattern
 */
function brailleUnicodeFrom4x2Bytemap(map)
{
  var pattern = 0;
  // Map dots to their corresponding bit positions in Braille
  // Standard Braille dot positions are:
  // 1 4    dot 1 = 0x01, dot 4 = 0x08
  // 2 5    dot 2 = 0x02, dot 5 = 0x10
  // 3 6    dot 3 = 0x04, dot 6 = 0x20
  // 7 8    dot 7 = 0x40, dot 8 = 0x80

  if (map[0][0] > 0) pattern |= 0x01;  // dot 1
  if (map[1][0] > 0) pattern |= 0x02;  // dot 2
  if (map[2][0] > 0) pattern |= 0x04;  // dot 3
  if (map[0][1] > 0) pattern |= 0x08;  // dot 4
  if (map[1][1] > 0) pattern |= 0x10;  // dot 5
  if (map[2][1] > 0) pattern |= 0x20;  // dot 6
  if (map[3][0] > 0) pattern |= 0x40;  // dot 7
  if (map[3][1] > 0) pattern |= 0x80;  // dot 8

  // Convert to Unicode
  return 0x2800 + pattern;  // 0x2800 is the Unicode Braille Pattern base
}

var xValues = [0, 1, 1, 1, 1, 0, 0, 0];
var yValues = [0, 0, 1, 2, 3, 3, 2, 1];

/**
 * Get x,y coordinates from index
 * @param {number} i - Index
 * @returns {Object} - Object with x and y properties
 */
function getXYFromI(i)
{
  i &= 0x7;
  return {
    x: xValues[i],
    y: yValues[i]
  };
}

/**
 * Initialize a 4x2 bytemap
 * @param {Array<Array<number>>} map - 4x2 array to initialize
 * @param {number} i - Animation counter
 */
function init4x2Bytemap(map, i) {
  // Clear the map
  for (var y = 0; y < 4; y++) {
    for (var x = 0; x < 2; x++) {
      map[y][x] = 0;
    }
  }

  var cycle = Math.floor(i / 16);
  cycle = cycle & 0xF;
  if (cycle >= 8) {
    cycle = 15 - cycle;
  }

  switch (cycle & 0x7) {
    case 7: map[0][1] = 0x1;
    case 6: map[1][1] = 0x1;
    case 5: map[2][1] = 0x1;
    case 4: map[3][1] = 0x1;
    case 3: map[3][0] = 0x1;
    case 2: map[2][0] = 0x1;
    case 1: map[1][0] = 0x1;
    case 0: break;
  }
}

function unicodeToHex(str) {
  var hex = '';
  for (var i = 0; i < str.length; i++) {
    // Get the UTF-16 code unit and pad to 4 digits
    hex += ('000' + str.charCodeAt(i).toString(16)).slice(-4);
  }
  return hex;
}

/**
 * Animate a 4x2 bytemap
 * @param {Array<Array<number>>} map - 4x2 array to animate
 * @param {number} i - Animation counter
 */
function animate4x2Bytemap(map, i)
{
  if ((i & 0x7) === 0) {
    init4x2Bytemap(map, i);
  } else {
    var prev = getXYFromI(i - 1);
    map[prev.y][prev.x] ^= 0x1;
  }

  var current = getXYFromI(i);
  map[current.y][current.x] ^= 0x1;
}

var frame = [context numberOfFrames] / 8;
var map = [
    [0, 0],
    [0, 0],
    [0, 0],
    [0, 0]
  ];
for( var i = frame & ~0x7; i <= frame; i++)
   animate4x2Bytemap(map, frame);
var unicode = brailleUnicodeFrom4x2Bytemap(map);
// unfortunately doesn't do braille
var braille = String.fromCharCode(unicode);

// some debug output to see mouse coordinates
[context useFontWithNameUTF8String:"symbols2"]
nvgFontFace( vg, "symbols2")
nvgTextColor( vg, CGColorMakeWithUTF8String('black'), CGColorMakeWithUTF8String('white'));
nvgFontSize( vg, 32);
nvgText( vg, 100, 100, braille + ' 0x' + unicode.toString(16), NULL);


var rotators = [ ".", "o", "O", "o" ];

braille = rotators[ (frame >> 2) % 4];

// the mouseLocation is actually a CGPoint, but MulleJS translates it into
// an array of floats
var point = [context mouseLocation];
var cx    = point[0];
var cy    = point[1];

// some debug output to see mouse coordinates
nvgTextColor( vg, CGColorMakeWithUTF8String('black'), CGColorMakeWithUTF8String('white'));
nvgFontFace( vg, "sans");
nvgFontSize( vg, 14);
nvgText( vg, 10, 16, braille + ' ' + cx.toString() + ',' + cy.toString(), NULL);


var colors = ['purple', 'yellow', 'orange', 'papaya'];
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
      nvgFillColor( vg, CGColorMakeWithUTF8String( colors[ i % 4]));
      nvgFill( vg);

   nvgRestore( vg);
}
