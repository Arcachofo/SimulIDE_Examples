/* Touch Screen Paint - SimulIDE example

   Display: TFT 240x320 (ILI9341), SPI
   TouchPad: resistive, 4 wires, on top of the display

   Top:    8 colors, the last one is a rainbow
   Bottom: brush size, mirror mode and clear
*/
#include <SPI.h>
#include <Adafruit_GFX.h>
#include <Adafruit_ILI9341.h>
#include <TouchScreen.h>

const byte TFT_RST = 8, TFT_DC = 9, TFT_CS = 10;
const byte XP = A2, XM = A3, YP = A4, YM = A5;  // XM and YP must be analog pins

// Values read by the touch library at the edges of the screen
const int RAW_LEFT = 211, RAW_RIGHT = 812, RAW_TOP = 809, RAW_BOTTOM = 216;

const int BAR = 32;                             // Height of the 2 bars
const int WIDTH = 240, HEIGHT = 320;
const int CX = WIDTH/2, CY = HEIGHT/2;          // Center of the mirrors

const uint16_t colors[7] = { 0xFFFF, 0xF800, 0xFD20, 0xFFE0, 0x07E0, 0x07FF, 0xF81F };
const byte RAINBOW = 7;

Adafruit_ILI9341 tft( TFT_CS, TFT_DC, TFT_RST );
TouchScreen touch( XP, YP, XM, YM, 300 );       // 300 ohm between XP and XM: needed to measure pressure

byte color = 1, brush = 3, mirror = 0;          // Brush: radius. Mirror: 0 = 1 side, 1 = 2 sides, 2 = 4 sides
byte hue = 0;
int  lastX = -1, lastY;

uint16_t rainbow()
{
  hue += 2;
  byte up = ( hue%43 )*6, down = 255-up;
  switch( hue/43 ){
    case 0:  return tft.color565( 255, up, 0 );
    case 1:  return tft.color565( down, 255, 0 );
    case 2:  return tft.color565( 0, 255, up );
    case 3:  return tft.color565( 0, down, 255 );
    case 4:  return tft.color565( up, 0, 255 );
    default: return tft.color565( 255, 0, down );
  }
}

void button( byte n, const char* text )         // Bottom bar: 5 buttons of 48 pixels
{
  bool on = n < 3 && brush == 1+n*2;
  int x = n*48;
  tft.fillRect( x+1, HEIGHT-BAR+1, 46, BAR-2, on ? 0xFFFF : 0x4208 );
  if( n < 3 ) tft.fillCircle( x+24, HEIGHT-BAR/2, 2+n*3, on ? 0x0000 : 0xFFFF );
  else{
    tft.setTextColor( 0xFFFF );
    tft.setCursor( x+24-3*strlen( text ), HEIGHT-BAR/2-4 );
    tft.print( text );
  }
}

void drawButtons()
{
  for( byte i=0; i<8; i++ ) tft.fillRect( i*30, BAR-4, 30, 4, i == color ? 0xFFFF : 0x0000 ); // Mark selected color
  for( byte i=0; i<3; i++ ) button( i, "" );
  button( 3, mirror == 0 ? "SIDES 1" : mirror == 1 ? "SIDES 2" : "SIDES 4" );
  button( 4, "CLEAR" );
}

void drawColors()
{
  for( byte i=0; i<7; i++ ) tft.fillRect( i*30, 0, 30, BAR-4, colors[i] );
  for( byte j=0; j<30; j++ ){ hue = j*8; tft.drawFastVLine( RAINBOW*30+j, 0, BAR-4, rainbow() ); }
}

void clearPaper(){ tft.fillRect( 0, BAR, WIDTH, HEIGHT-2*BAR, 0x0000 ); }

void dot( int x, int y, uint16_t c )
{
  y = constrain( y, BAR+brush, HEIGHT-BAR-1-brush ); // Don't paint over the bars
  tft.fillCircle( x, y, brush, c );
}

void paint( int x, int y )
{
  uint16_t c = color == RAINBOW ? rainbow() : colors[color];
  dot( x, y, c );
  if( mirror >= 1 ) dot( 2*CX-1-x, y, c );
  if( mirror == 2 )
  {
    dot( x, 2*CY-1-y, c );
    dot( 2*CX-1-x, 2*CY-1-y, c );
  }
}

void line( int x0, int y0, int x1, int y1 )     // Join the points: the mouse can move fast
{
  int steps = max( abs( x1-x0 ), abs( y1-y0 ) )/( ( brush+1 )/2 ); // Bigger brush: bigger steps
  for( int i=1; i<=steps; i++ )
    paint( x0+(long)( x1-x0 )*i/steps, y0+(long)( y1-y0 )*i/steps );
  if( steps == 0 ) paint( x1, y1 );
}

void setup()
{
  tft.begin();
  tft.fillScreen( 0x0000 );
  drawColors();
  drawButtons();
}

void loop()
{
  static bool touched = false;
  static byte released = 0;

  TSPoint p = touch.getPoint();
  bool now = p.z > 10 && p.z < 1000;            // Pressure in ohm: 0 or very high = not touched

  if( !now )
  {
    if( released < 5 ) released++;              // A single bad reading is normal while moving
    else{ touched = false; lastX = -1; }
    return;
  }
  released = 0;

  TSPoint q = touch.getPoint();                 // X and Y are read one after the other: if it moved
  if( abs( q.x-p.x ) > 3 || abs( q.y-p.y ) > 3 ) return; // in between, the point is wrong

  int x = constrain( map( p.x, RAW_LEFT, RAW_RIGHT, 0, WIDTH ),  0, WIDTH-1 );
  int y = constrain( map( p.y, RAW_TOP, RAW_BOTTOM, 0, HEIGHT ), 0, HEIGHT-1 );

  if( y >= BAR && y < HEIGHT-BAR )              // Paint
  {
    if( lastX < 0 ) paint( x, y );
    else if( x != lastX || y != lastY ) line( lastX, lastY, x, y );
    lastX = x;
    lastY = y;
  }
  else{                                         // Buttons: act only once for each touch
    lastX = -1;
    if( !touched )
    {
      if( y < BAR )      color = x/30;
      else if( x < 144 ) brush = 1+( x/48 )*2;
      else if( x < 192 ) mirror = ( mirror+1 )%3;
      else               clearPaper();
      drawButtons();
    }
  }
  touched = true;
}
