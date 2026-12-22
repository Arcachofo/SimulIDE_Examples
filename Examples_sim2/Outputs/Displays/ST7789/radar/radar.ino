/*
  Radar: SimulIDE example for the ST7789 display and the HC-SR04 sensor.

  The servo turns the antenna, and the sensor measures the distance in each
  direction. The light of each echo fades slowly until the antenna comes back.

  The sea: in SimulIDE the sensor can't see where the antenna is pointing. So an
  analog multiplexer connects it to a different ship in each direction.
  A real radar doesn't need it.

  Libraries: Adafruit ST7735 and ST7789, Adafruit GFX, Adafruit BusIO.
*/
#include <SPI.h>
#include <Servo.h>
#include <Adafruit_GFX.h>
#include <Adafruit_ST7789.h>

const int PIN_SEA[4] = { 5, 4, 3, 2 };   // Direction, for the multiplexer
const int PIN_ECHO   = 6;
const int PIN_TRIG   = 7;
const int PIN_RST    = 8;
const int PIN_DC     = 9;
const int PIN_CS     = 10;               // DI: 11, CK: 13
const int PIN_SERVO  = A0;
const int PIN_SOUND  = A1;

const int CENTER_X = 160;                // Radar center and size in the display
const int CENTER_Y = 158;
const int RADIUS   = 150;

const int MAX_CM   = 400;                // Distance at the border
const int ALARM_CM = 50;                 // Closer than this: alarm

const int STEP     = 3;                  // Degrees
const int LAST     = 180/STEP;           // Directions: 0 (left) to 60 (right)

const uint16_t WHITE = 0xFFFF;
const uint16_t GREY  = 0x8410;
const uint16_t RED   = 0xF9A6;
const uint16_t BACK  = 0x00A0;           // Very dark green
const uint16_t GRID  = 0x0320;

const int TAIL = 3;                      // The light behind the antenna
const uint16_t TAIL_COLOR[TAIL+1] = { 0x07E8, 0x0460, 0x0240, BACK };

const int AGES = 4;                      // The echo loses light at these steps
const int      AGE[AGES]       = { 0, 12, 26, 42 };
const uint16_t AGE_COLOR[AGES] = { 0xE7F0, 0x9FE8, 0x5E45, 0x3C23 };

Adafruit_ST7789 tft( PIN_CS, PIN_DC, PIN_RST );
Servo servo;

int  echo[LAST+1];                       // Last distance in each direction. 0: nothing
long visit[LAST+1];                      // Step when it was measured
long now = 0;                            // Step number
int  nearest = 0;                        // In this sweep
bool sawShip = false;

int directionAt( long step )             // The antenna goes to the right and comes back
{
  int i = step % (2*LAST);
  return i <= LAST ? i : 2*LAST-i;
}

// Point at some distance from the center. Direction can be between two: 1.5
int px( float direction, int radius ) { return round( CENTER_X - radius*cos( direction*STEP*DEG_TO_RAD ) ); }
int py( float direction, int radius ) { return round( CENTER_Y - radius*sin( direction*STEP*DEG_TO_RAD ) ); }

float before( int direction ) { return max( direction-0.5, 0.0 ); }
float after(  int direction ) { return min( direction+0.5, (float)LAST ); }

void drawSlice( int direction, uint16_t color )
{
  float a = before( direction ), b = after( direction );
  tft.fillTriangle( CENTER_X, CENTER_Y, px( a, RADIUS ), py( a, RADIUS )
                                      , px( b, RADIUS ), py( b, RADIUS ), color );
}

void drawGrid( int direction )
{
  float a = before( direction ), b = after( direction );
  for( int m=1; m<=4; m++ ){                          // A circle each meter
    int r = m*RADIUS/4;
    tft.drawLine( px( a, r ), py( a, r ), px( b, r ), py( b, r ), GRID );
  }
  if( direction % 10 == 0 )                           // A line each 30 degrees
    tft.drawLine( px( direction, RADIUS/4 ), py( direction, RADIUS/4 ), px( direction, RADIUS ), py( direction, RADIUS ), GRID );
}

void drawEcho( int direction, int age )
{
  int cm = echo[direction];
  if( cm == 0 ) return;

  uint16_t color = cm < ALARM_CM ? RED : AGE_COLOR[age];
  int r  = (long)cm*RADIUS/MAX_CM;
  int r1 = max( r-3, 1 );
  int r2 = min( r+3, RADIUS );
  float a = before( direction ), b = after( direction );
  tft.fillTriangle( px( a, r1 ), py( a, r1 ), px( a, r2 ), py( a, r2 ), px( b, r2 ), py( b, r2 ), color );
  tft.fillTriangle( px( a, r1 ), py( a, r1 ), px( b, r1 ), py( b, r1 ), px( b, r2 ), py( b, r2 ), color );
}

void drawLight()                                      // Antenna, its tail and old echoes
{
  for( int i=TAIL; i>=0; i-- ){
    int direction = directionAt( now-i );
    if( now < i || visit[direction] != now-i ) continue;   // Visited again later
    drawSlice( direction, TAIL_COLOR[i] );
    if( i == TAIL ) drawGrid( direction );
    if( i > 0 ) drawEcho( direction, 0 );
  }
  for( int i=1; i<AGES; i++ ){
    int direction = directionAt( now-AGE[i] );
    if( now >= AGE[i] && visit[direction] == now-AGE[i] ) drawEcho( direction, i );
  }
}

int measure()                                         // Distance in cm. 0: nothing
{
  digitalWrite( PIN_TRIG, HIGH );
  delayMicroseconds( 12 );
  digitalWrite( PIN_TRIG, LOW );
  unsigned long us = pulseIn( PIN_ECHO, HIGH, 40000 );
  int cm = us*0.0344/2 + 0.5;                         // Sound: 344 m/s, go and back
  if( cm < 4 || cm > MAX_CM ) return 0;
  return cm;
}

void turnAntenna( int direction )
{
  int angle = direction*STEP;
  servo.write( angle );

  int sea = min( angle*16/180, 15 );                  // 16 directions
  for( int i=0; i<4; i++ ) digitalWrite( PIN_SEA[i], bitRead( sea, i ) );
}

void printDistance( int x, int cm )
{
  char text[8] = " --- ";
  if( cm > 0 ){
    dtostrf( cm/100.0, 4, 2, text );
    strcat( text, "m" );
  }
  tft.setTextSize( 3 );
  tft.setTextColor( cm > 0 && cm < ALARM_CM ? RED : WHITE, 0 );
  tft.setCursor( x, 196 );
  tft.print( text );
}

void printAngle( int angle )
{
  char text[5];
  sprintf( text, "%3d", angle );
  tft.setTextSize( 3 );
  tft.setTextColor( WHITE, 0 );
  tft.setCursor( 10, 196 );
  tft.print( text );
}

void printLabel( int x, int y, const __FlashStringHelper* text )
{
  tft.setCursor( x, y );
  tft.print( text );
}

void setup()
{
  for( int i=0; i<4; i++ ) pinMode( PIN_SEA[i], OUTPUT );
  pinMode( PIN_TRIG, OUTPUT );
  servo.attach( PIN_SERVO, 1000, 2000 );

  tft.init( 240, 320 );
  tft.setRotation( 1 );
  tft.fillScreen( 0 );
  for( int i=0; i<=LAST; i++ ){
    drawSlice( i, BACK );
    visit[i] = -1;
  }
  for( int i=0; i<=LAST; i++ ) drawGrid( i );

  tft.setTextColor( GREY );
  printLabel( 10,  180, F("ANGLE") );
  printLabel( 100, 180, F("DISTANCE") );
  printLabel( 215, 180, F("NEAREST") );
  printLabel( CENTER_X+34,  162, F("1m") );
  printLabel( CENTER_X+69,  162, F("2m") );
  printLabel( CENTER_X+106, 162, F("3m") );
  printLabel( CENTER_X+140, 162, F("4m") );
  printDistance( 100, 0 );
  printDistance( 215, 0 );
}

void loop()
{
  int direction = directionAt( now );
  turnAntenna( direction );
  visit[direction] = now;
  drawLight();                                        // The servo moves in the meantime
  printAngle( direction*STEP );

  int cm = measure();
  echo[direction] = cm;
  drawEcho( direction, 0 );

  if( cm > 0 ){
    if( cm < ALARM_CM ) tone( PIN_SOUND, 1500, 40 );
    else if( !sawShip ) tone( PIN_SOUND, 700, 40 );   // Sonar "ping", once per ship
    if( !sawShip ) printDistance( 100, cm );
    if( nearest == 0 || cm < nearest ) nearest = cm;
  }
  sawShip = cm > 0;

  if( now > 0 && now % LAST == 0 ){                   // End of this sweep
    printDistance( 215, nearest );
    nearest = 0;
  }
  now++;
}
