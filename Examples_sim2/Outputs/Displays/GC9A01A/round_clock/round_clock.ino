/*
  Round clock: SimulIDE example for the GC9A01A display and the DS1307 clock.

  The DS1307 gives the time, and the Arduino draws the clock.
  Only the parts that change are drawn again: this is fast and doesn't flicker.

  Libraries: Adafruit GC9A01A, Adafruit GFX, Adafruit BusIO, RTClib.
*/
#include <SPI.h>
#include <Wire.h>
#include <Adafruit_GFX.h>
#include <Adafruit_GC9A01A.h>
#include <Fonts/FreeSansBold12pt7b.h>
#include <RTClib.h>

const int PIN_RST = 8;
const int PIN_DC  = 9;
const int PIN_CS  = 10;   // DI: 11, CK: 13

const uint16_t BACK    = 0x0863;   // Very dark blue
const uint16_t DOT_OFF = 0x31C9;   // Grey
const uint16_t DOT_ON  = 0x07FF;   // Cyan
const uint16_t WHITE   = 0xFFFF;
const uint16_t RED     = 0xF9A6;
const uint16_t YELLOW  = 0xFEA0;

const int CENTER = 120;            // Display is 240x240

Adafruit_GC9A01A tft( PIN_CS, PIN_DC, PIN_RST );
RTC_DS1307 rtc;

float hourPos, minutePos, secondPos;   // Angles now in the display (turns: 0 to 1)
int   lastSecond = -1;
int   lastMinute = -1;

// Point at some distance from the center. turn: 0 is up, 0.25 is right
int px( float turn, float radius ) { return round( CENTER + radius*sin( turn*TWO_PI ) ); }
int py( float turn, float radius ) { return round( CENTER - radius*cos( turn*TWO_PI ) ); }

void drawHand( float turn, int length, int width, uint16_t color )
{
  int tipX  = px( turn, length ),        tipY  = py( turn, length );
  int leftX = px( turn-0.25, width ),    leftY = py( turn-0.25, width );
  int rightX= px( turn+0.25, width ),    rightY= py( turn+0.25, width );
  int tailX = px( turn+0.5, 14 ),        tailY = py( turn+0.5, 14 );

  tft.fillTriangle( leftX, leftY, rightX, rightY, tipX,  tipY,  color );
  tft.fillTriangle( leftX, leftY, rightX, rightY, tailX, tailY, color );
}

void drawDot( int second, uint16_t color )
{
  float turn = second/60.0;
  tft.fillCircle( px( turn, 113 ), py( turn, 113 ), second % 5 ? 2 : 4, color );
}

void drawNumbers()
{
  tft.setFont( &FreeSansBold12pt7b );
  tft.setTextColor( WHITE );
  for( int hour=1; hour<=12; hour++ ){
    char text[3];
    itoa( hour, text, 10 );
    int16_t x, y;
    uint16_t w, h;
    tft.getTextBounds( text, 0, 0, &x, &y, &w, &h );   // To center the number
    tft.setCursor( px( hour/12.0, 92 )-w/2-x, py( hour/12.0, 92 )-h/2-y );
    tft.print( text );
  }
  tft.setFont();
}

void drawDate( DateTime &now )
{
  char text[] = "DD MMM";
  tft.setTextSize( 1 );
  tft.setTextColor( YELLOW, BACK );
  tft.setCursor( CENTER-18, 158 );
  tft.print( now.toString( text ) );
}

void setup()
{
  tft.begin();
  tft.fillScreen( BACK );
  if( !rtc.begin() ){
    tft.setCursor( 60, CENTER );
    tft.print( F("DS1307 not found!") );
    while( true );
  }
  if( !rtc.isrunning() ) rtc.adjust( DateTime( F(__DATE__), F(__TIME__) ) );
  drawNumbers();
}

void loop()
{
  DateTime now = rtc.now();
  int second = now.second();
  if( second == lastSecond ) return;           // Nothing to do until next second

  if( lastSecond >= 0 ) drawHand( secondPos, 76, 2, BACK );          // Erase

  if( now.minute() != lastMinute ){
    if( lastMinute >= 0 ){
      drawHand( hourPos,   46, 6, BACK );
      drawHand( minutePos, 70, 5, BACK );
    }
    lastMinute = now.minute();
    minutePos  = lastMinute/60.0;
    hourPos    = ( now.hour()%12 + minutePos )/12;
    for( int i=0; i<60; i++ ) drawDot( i, i <= second ? DOT_ON : DOT_OFF );
  }
  for( int i=lastSecond+1; i<=second; i++ ) drawDot( i, DOT_ON );    // Usually only one

  lastSecond = second;
  secondPos  = second/60.0;

  drawDate( now );
  drawHand( hourPos,   46, 6, WHITE );
  drawHand( minutePos, 70, 5, WHITE );
  drawHand( secondPos, 76, 2, RED );
  tft.fillCircle( CENTER, CENTER, 4, RED );
}
