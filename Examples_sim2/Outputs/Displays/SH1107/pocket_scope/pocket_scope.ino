/*
  Pocket oscilloscope: SimulIDE example for the SH1107 display.

  Measures the voltage at A0 (0 to 5 V) and draws the wave.
  The slider at A1 changes the time scale.

  Library: U8g2.
*/
#include <Wire.h>
#include <U8g2lib.h>

const int PIN_WAVE = A0;
const int PIN_TIME = A1;

const int WIDTH    = 128;
const int SAMPLES  = 256;     // Twice the width, to look for the start of the wave
const int DIVISION = 16;      // Pixels per time division
const int TOP      = 13;      // Screen: 5 V
const int BOTTOM   = 113;     // Screen: 0 V. 20 pixels per Volt

const int SCALES = 5;
const unsigned int SCALE_US[SCALES] = { 500, 1000, 2000, 5000, 10000 };  // us per division
const char* const SCALE_NAME[SCALES] = { "0.5 ms", "1 ms", "2 ms", "5 ms", "10 ms" };

// This display works with X Offset disabled in SimulIDE
U8G2_SH1107_SEEED_128X128_2_HW_I2C screen( U8G2_R0 );

byte  samples[SAMPLES];       // 0 is 0 V, 255 is 5 V
int   scale;
int   start;                  // First sample to draw
float frequency;              // 0: not known
bool  tooFast;                // Not enough samples in each wave
byte  minimum, maximum;

void measure()
{
  scale = map( analogRead( PIN_TIME ), 0, 1024, 0, SCALES );
  analogRead( PIN_WAVE );                            // Let the input change to A0

  // Read the wave. Each sample waits for its exact time
  unsigned long step = SCALE_US[scale];              // Time of 16 samples
  unsigned long begin = micros();
  for( int i=0; i<SAMPLES; i++ ){
    while( micros()-begin < i*step/DIVISION );
    samples[i] = analogRead( PIN_WAVE ) >> 2;
  }
}

void analyze()
{
  minimum = 255;
  maximum = 0;
  for( int i=0; i<SAMPLES; i++ ){
    minimum = min( minimum, samples[i] );
    maximum = max( maximum, samples[i] );
  }
  start = 0;
  frequency = 0;
  tooFast = false;
  if( maximum-minimum < 10 ) return;                 // No wave, just a flat line

  // Look for the points where the wave goes up through the middle
  int   middle = ( minimum+maximum )/2;
  int   low    = middle - ( maximum-minimum )/8;     // Must go below this first: ignores noise
  bool  ready  = false;
  int   count  = 0;
  float first = 0, last = 0;

  for( int i=1; i<SAMPLES; i++ ){
    if( samples[i] < low ) ready = true;
    if( !ready || samples[i] < middle ) continue;
    ready = false;

    // Exact point between 2 samples
    last = i - (float)( samples[i]-middle )/max( samples[i]-samples[i-1], 1 );
    if( count == 0 ){
      first = last;
      if( i <= SAMPLES-WIDTH ) start = i;            // Always start here: the wave stays still
    }
    count++;
  }
  if( count > 1 ){
    float period = ( last-first )/( count-1 );       // In samples
    if( period < 6 ) tooFast = true;                 // The result would be wrong
    else frequency = 1e6*DIVISION/( period*SCALE_US[scale] );
  }
}

int toY( byte sample ) { return BOTTOM - (long)sample*( BOTTOM-TOP )/255; }

void draw()
{
  screen.firstPage();
  do {
    screen.drawStr( 0, 8, SCALE_NAME[scale] );       // Texts
    screen.setCursor( 74, 8 );
    if     ( tooFast )       screen.print( F("Too fast") );
    else if( frequency > 0 ){ screen.print( frequency, 1 ); screen.print( F(" Hz") ); }
    else                     screen.print( F("--- Hz") );

    screen.setCursor( 0, 126 );
    screen.print( F("Min ") );  screen.print( minimum*5.0/255, 2 );
    screen.setCursor( 74, 126 );
    screen.print( F("Max ") );  screen.print( maximum*5.0/255, 2 );

    for( int y=TOP; y<=BOTTOM; y+=20 )               // Grid
      for( int x=0; x<WIDTH; x+=4 ) screen.drawPixel( x, y );
    for( int x=0; x<WIDTH; x+=DIVISION )
      for( int y=TOP; y<=BOTTOM; y+=4 ) screen.drawPixel( x, y );

    int lastY = toY( samples[start] );               // Wave
    for( int x=0; x<WIDTH; x++ ){
      int y = toY( samples[start+x] );
      screen.drawVLine( x, min( y, lastY ), abs( y-lastY )+1 );
      lastY = y;
    }
  } while( screen.nextPage() );
}

void setup()
{
  // Faster analog readings: 16 us instead of 112 us
  ADCSRA = ( ADCSRA & ~7 ) | 4;

  screen.begin();
  screen.setFont( u8g2_font_6x10_tr );
}

void loop()
{
  measure();
  analyze();
  draw();
}
