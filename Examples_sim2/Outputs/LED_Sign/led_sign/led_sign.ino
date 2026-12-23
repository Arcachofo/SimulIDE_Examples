/* LED Sign - SimulIDE example

   Two scrolling signs show the same text:

   - 8 modules of 8 x 8 LEDs with MAX7219: the chips keep the LEDs on,
     the Arduino only sends what is on, using SPI (3 wires).
   - 40 x 8 RGB LEDs WS2812: every LED has a chip inside. All the colors go
     one after the other in only one wire, with pulses of 0.4 and 0.8 us.

   Serial, 1200 baud: send a new text.
   Button: next color effect.

   Library: Adafruit NeoPixel
*/
#include <SPI.h>
#include <Adafruit_NeoPixel.h>
#include "font.h"

const byte BUTTON = 2, RGB_PIN = 6, CS = 10;  // SPI: 11 = data, 13 = clock

const int MODULES = 8;                        // MAX7219
const int COLS = 40, ROWS = 8;                // WS2812

Adafruit_NeoPixel rgb( COLS*ROWS, RGB_PIN, NEO_GRB + NEO_KHZ800 );

char text[81] = "Hello from SimulIDE!  Write here your own text...";
char newText[81];
byte newSize;

int  position;                                // First column of the text in the sign
byte frame;                                   // For the animations
byte bright;                                  // 0 to 255

enum Effect { RAINBOW, FIRE, STARS, WAVES, EFFECTS };
byte effect = RAINBOW;

// ---- Text ------------------------------------------------------------------------

byte textColumn( int x )                      // The 8 pixels of one column of the text
{
  if( x < 0 || x >= (int)strlen( text )*6 ) return 0;
  if( x%6 == 5 ) return 0;                    // Space between letters

  byte c = text[x/6];
  if( c < 32 || c > 126 ) c = '?';
  return pgm_read_byte( &FONT[c-32][x%6] );
}

void readSerial()                             // The text ends with a new line, or with a pause
{
  static byte pause;                          // Turns without receiving
  bool end = false;

  if( Serial.available() ) pause = 0;
  else if( pause < 10 )    pause++;

  while( Serial.available() && !end )
  {
    char c = Serial.read();
    if( c == '\r' || c == '\n' ) end = true;
    else if( newSize < sizeof( newText )-1 ) newText[newSize++] = c;
  }
  if( newSize == 0 || ( !end && pause < 10 ) ) return;

  newText[newSize] = 0;
  strcpy( text, newText );
  newSize  = 0;
  position = 0;
  Serial.println( text );
}

// ---- MAX7219 ---------------------------------------------------------------------

void sendAll( byte reg, byte value )          // Same value to all the modules
{
  digitalWrite( CS, LOW );
  for( byte i=0; i<MODULES; i++ ) SPI.transfer16( reg<<8 | value );
  digitalWrite( CS, HIGH );
}

void startMax()
{
  pinMode( CS, OUTPUT );
  digitalWrite( CS, HIGH );
  SPI.begin();
  sendAll( 0x0F, 0 );                         // Test mode off
  sendAll( 0x09, 0 );                         // No decoder: we send the pixels
  sendAll( 0x0B, 7 );                         // Use the 8 rows
  for( byte row=1; row<=8; row++ ) sendAll( row, 0 );
  sendAll( 0x0C, 1 );                         // On
}

void showMax()
{
  byte columns[MODULES*8];
  for( byte x=0; x<MODULES*8; x++ ) columns[x] = textColumn( position-MODULES*8+x );

  sendAll( 0x0A, bright/16 );                 // Brightness: 0 to 15

  for( byte row=0; row<8; row++ )
  {
    digitalWrite( CS, LOW );
    for( byte m=0; m<MODULES; m++ )
    {
      byte pixels = 0;
      for( byte i=0; i<8; i++ ) pixels = pixels<<1 | bitRead( columns[m*8+i], row );
      SPI.transfer16( (row+1)<<8 | pixels );
    }
    digitalWrite( CS, HIGH );                 // All the modules change now
  }
}

// ---- WS2812 ----------------------------------------------------------------------

uint32_t dim( byte r, byte g, byte b )        // Apply the brightness
{
  return rgb.Color( r*bright>>8, g*bright>>8, b*bright>>8 );
}

uint32_t wheel( byte pos, byte level )        // Colors of the rainbow
{
  byte a = pos%85*3, r, g, b;
  if     ( pos < 85 )  { r = 255-a; g = a;     b = 0;     }
  else if( pos < 170 ) { r = 0;     g = 255-a; b = a;     }
  else                 { r = a;     g = 0;     b = 255-a; }
  return dim( r*level>>8, g*level>>8, b*level>>8 );
}

uint32_t pixelColor( byte x, byte y, bool on )
{
  switch( effect )
  {
    case FIRE: {                              // White text in the flames
      if( on ) return dim( 255, 255, 255 );
      int heat = ( rgb.sine8( x*19+frame*5 ) + rgb.sine8( x*43-frame*9 ) )/3 + y*36 - 170;
      heat += random( 40 );
      if( heat < 0 ) return 0;
      if( heat > 255 ) heat = 255;
      return dim( heat, heat > 90 ? (heat-90)/2 : 0, 0 );
    }
    case STARS: {                             // Yellow text in the night
      if( on ) return dim( 255, 210, 40 );
      byte star = x*73+y*151+(x*y)*29;        // Always the same stars
      if( star > 24 ) return dim( 0, 0, 30 );
      byte light = rgb.sine8( star*10+frame*4 );
      return dim( light, light, max( light, 30 ) );
    }
    case WAVES:                               // Black text in the waves
      if( on ) return 0;
      return wheel( ( rgb.sine8( x*6+frame*2 ) + rgb.sine8( y*20-frame*3 ) )/2+frame, 200 );

    default:                                  // Text with the colors of the rainbow
      return on ? wheel( x*5+y*4-frame*4, 255 ) : 0;
  }
}

void showRgb()
{
  for( byte x=0; x<COLS; x++ )
  {
    byte column = textColumn( position-COLS+x );
    for( byte y=0; y<ROWS; y++ ) rgb.setPixelColor( y*COLS+x, pixelColor( x, y, bitRead( column, y ) ) );
  }
  rgb.show();  // 320 LEDs x 24 bits x 1.25 us = 9.6 ms without interrupts.
}              // At 1200 baud a character takes 8.3 ms: we don't lose any

// ----------------------------------------------------------------------------------

void setup()
{
  Serial.begin( 1200 );
  pinMode( BUTTON, INPUT_PULLUP );
  startMax();
  rgb.begin();
  Serial.println( F("Write your text:") );
}

void loop()
{
  static bool lastButton = HIGH;
  bool button = digitalRead( BUTTON );
  if( button == LOW && lastButton == HIGH ) effect = ( effect+1 )%EFFECTS;
  lastButton = button;

  readSerial();
  bright = analogRead( A1 )/4;

  showMax();
  showRgb();

  frame++;                                    // Next step: one pixel to the left
  if( ++position > (int)strlen( text )*6+MODULES*8 ) position = 0;

  for( int wait = ( 1023-analogRead( A0 ) )/10; wait > 0; wait-- ) delay( 1 );
}
