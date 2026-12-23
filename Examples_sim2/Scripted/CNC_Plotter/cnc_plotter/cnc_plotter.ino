/* CNC Plotter - SimulIDE example

   2 stepper motors move the pen, a servo lifts it.
   Same pins as the Arduino "CNC Shield".

   Button: next drawing
   Serial (115200):
     Any text:       write it on the paper
     G0 X10 Y20      move the pen to X, Y (mm)
     G1 X50 Y80      draw a line to X, Y
     G28             go home
     N               new sheet of paper
*/
#include <Servo.h>

const byte STEP_X = 2, STEP_Y = 3, DIR_X = 5, DIR_Y = 6, ENABLE = 8;
const byte LIM_X = 9, LIM_Y = 10, PEN = 11, PAPER = 7, BUTTON = 4;

const float STEPS_MM = 10;                    // 400 half steps per turn, 40 mm per turn
const int   WIDTH = 200, HEIGHT = 152;        // Paper: mm

Servo pen;
long  posX, posY;                             // Position in steps
bool  penIsDown;
bool  stop;                                   // Leave this drawing
bool  drawing;                                // Text is not interrupted by more text
int   nextLine = 0;                           // Text: distance from the top of the paper

// ---- Vector font: 4 x 6 grid. Each pair is a point: x, y. Space: lift the pen -----

const char F33[] PROGMEM = "2622 2120";              // !
const char F39[] PROGMEM = "2624";                   // '
const char F40[] PROGMEM = "36252130";               // (
const char F41[] PROGMEM = "16252110";               // )
const char F43[] PROGMEM = "0343 2521";              // +
const char F44[] PROGMEM = "2110";                   // ,
const char F45[] PROGMEM = "1333";                   // -
const char F46[] PROGMEM = "2021";                   // .
const char F47[] PROGMEM = "0046";                   // /
const char F48[] PROGMEM = "100105163645413010 0145";
const char F49[] PROGMEM = "152620 1030";
const char F50[] PROGMEM = "05163645440040";
const char F51[] PROGMEM = "0516364544334241301001 1333";
const char F52[] PROGMEM = "360242";
const char F53[] PROGMEM = "460603334241301001";
const char F54[] PROGMEM = "4536160501103041423303";
const char F55[] PROGMEM = "064610";
const char F56[] PROGMEM = "13040516364544331302011030414233";
const char F57[] PROGMEM = "0110304145361605041343";
const char F58[] PROGMEM = "2122 2425";              // :
const char F61[] PROGMEM = "0242 0444";              // =
const char F63[] PROGMEM = "05163645442322 2120";     // ?
const char F65[] PROGMEM = "0004264440 0242";
const char F66[] PROGMEM = "00063645443342413000 0333";
const char F67[] PROGMEM = "4536160501103041";
const char F68[] PROGMEM = "00062644422000";
const char F69[] PROGMEM = "46060040 0333";
const char F70[] PROGMEM = "460600 0333";
const char F71[] PROGMEM = "45361605011030414323";
const char F72[] PROGMEM = "0006 4046 0343";
const char F73[] PROGMEM = "1030 2026 1636";
const char F74[] PROGMEM = "4641301001";
const char F75[] PROGMEM = "0006 4602 1340";
const char F76[] PROGMEM = "060040";
const char F77[] PROGMEM = "0006234640";
const char F78[] PROGMEM = "00064046";
const char F79[] PROGMEM = "100105163645413010";
const char F80[] PROGMEM = "00063645443303";
const char F81[] PROGMEM = "100105163645413010 2240";
const char F82[] PROGMEM = "00063645443303 2340";
const char F83[] PROGMEM = "453616050413334241301001";
const char F84[] PROGMEM = "0646 2620";
const char F85[] PROGMEM = "060110304146";
const char F86[] PROGMEM = "062046";
const char F87[] PROGMEM = "0610233046";
const char F88[] PROGMEM = "0046 0640";
const char F89[] PROGMEM = "062346 2320";
const char F90[] PROGMEM = "06460040";

const char* const font[] PROGMEM = {
  F33, 0, 0, 0, 0, 0, F39, F40, F41, 0, F43, F44, F45, F46, F47,
  F48, F49, F50, F51, F52, F53, F54, F55, F56, F57, F58, 0, 0, F61, 0, F63, 0,
  F65, F66, F67, F68, F69, F70, F71, F72, F73, F74, F75, F76, F77, F78, F79,
  F80, F81, F82, F83, F84, F85, F86, F87, F88, F89, F90 };

// ---- Serial ---------------------------------------------------------------

const int SIZE = 700;                         // You can send a small G-code program
char received[SIZE];
int  first = 0, last = 0;
unsigned long lastTime;

void readSerial()                             // Called also while the motors are moving
{
  while( Serial.available() )
  {
    char c = Serial.read();
    int  n = ( last+1 )%SIZE;
    if( n != first ){ received[last] = c; last = n; }
    lastTime = millis();
  }
}

void wait( unsigned int ms )
{
  unsigned long start = millis();
  while( millis()-start < ms ) readSerial();
}

// ---- Motors ---------------------------------------------------------------

void setPen( bool down )
{
  if( down == penIsDown ) return;
  penIsDown = down;
  pen.write( down ? 45 : 90 );
  wait( 130 );                                // Time for the servo to move
}

void pulse( byte pin )
{
  digitalWrite( pin, HIGH );
  delayMicroseconds( 2 );
  digitalWrite( pin, LOW );
}

unsigned long stepTime()                      // Speed: from 10 to 200 mm/s
{
  int speed = map( analogRead( A0 ), 0, 1023, 10, 200 );
  return 1000000/( speed*STEPS_MM );
}

void moveTo( float x, float y )               // Both motors at the same time: straight line
{
  if( stop ) return;

  long toX = lround( constrain( x, 0, WIDTH )*STEPS_MM );
  long toY = lround( constrain( y, 0, HEIGHT )*STEPS_MM );
  long dx = labs( toX-posX ), dy = labs( toY-posY );
  int  sx = toX > posX ? 1 : -1, sy = toY > posY ? 1 : -1;
  long error = dx-dy;

  digitalWrite( DIR_X, sx > 0 );
  digitalWrite( DIR_Y, sy > 0 );

  static unsigned long next = 0;
  unsigned long time = stepTime();
  if( micros()-next > 5000 ) next = micros();

  while( posX != toX || posY != toY )
  {
    readSerial();
    if( !digitalRead( BUTTON ) || ( drawing && first != last ) ){ stop = true; return; }

    long e = 2*error;
    if( e > -dy ){ error -= dy; posX += sx; pulse( STEP_X ); }
    if( e <  dx ){ error += dx; posY += sy; pulse( STEP_Y ); }

    next += time;
    while( (long)( micros()-next ) < 0 ) readSerial();
  }
}

void goTo( float x, float y )                 // Move without drawing
{
  if( stop ) return;
  if( labs( lround( x*STEPS_MM )-posX ) < 4 && labs( lround( y*STEPS_MM )-posY ) < 4 ) return; // Already here
  setPen( false );
  moveTo( x, y );
}

void lineTo( float x, float y )
{
  if( stop ) return;
  setPen( true );
  moveTo( x, y );
}

void goHome()                                 // Move until the limit switches say stop
{
  setPen( false );
  digitalWrite( DIR_X, LOW );
  digitalWrite( DIR_Y, LOW );
  bool x = false, y = false;
  while( !x || !y )
  {
    x = digitalRead( LIM_X );
    y = digitalRead( LIM_Y );
    if( !x ) pulse( STEP_X );
    if( !y ) pulse( STEP_Y );
    readSerial();
    delayMicroseconds( 900 );
  }
  posX = posY = 0;
}

void newPaper()
{
  setPen( false );
  digitalWrite( PAPER, HIGH );
  wait( 10 );
  digitalWrite( PAPER, LOW );
  nextLine = 0;
}

// ---- Text -----------------------------------------------------------------

void drawChar( char c, float x, float y, float size )
{
  c = toupper( c );
  if( c < 33 || c > 90 ) return;
  const char* p = (const char*)pgm_read_ptr( &font[c-33] );
  if( !p ) return;

  bool first = true;
  while( char a = pgm_read_byte( p++ ) )
  {
    if( a == ' ' ){ first = true; continue; }
    float px = x+( a-'0' )*size;
    float py = y+( pgm_read_byte( p++ )-'0' )*size;
    if( first ) goTo( px, py );
    else        lineTo( px, py );
    first = false;
  }
}

void writeText( const char* text )            // The size depends on the length
{
  byte  n = strlen( text );
  float size = min( 4.0, ( WIDTH-20 )/( n*5.5 ) );

  if( nextLine+size*6+12 > HEIGHT ) newPaper();
  float x = ( WIDTH-( n*5.5-1.5 )*size )/2;
  float y = HEIGHT-nextLine-10-size*6;
  nextLine += size*6+8;

  for( byte i=0; i<n; i++ ) drawChar( text[i], x+i*5.5*size, y, size );
}

// ---- Drawings -------------------------------------------------------------

void spirograph( float cx, float cy, float size, int teeth, int ring, float hole )
{
  float r = (float)teeth/ring;                // Small wheel turning inside of the ring
  float k = size/( 1-r+hole );
  int   a = ring, b = teeth;
  while( b ){ int t = a%b; a = b; b = t; }    // a: greatest common divisor
  int   steps = teeth/a*90;

  for( int i=0; i<=steps && !stop; i++ )
  {
    float t = i*TWO_PI/90;
    float t2 = t*( 1-r )/r;
    float x = cx+k*( ( 1-r )*cos( t )+hole*cos( t2 ) );
    float y = cy+k*( ( 1-r )*sin( t )-hole*sin( t2 ) );
    if( i ) lineTo( x, y );
    else    goTo( x, y );
  }
}

void koch( float x0, float y0, float x1, float y1, byte level )
{
  if( stop ) return;
  if( level == 0 ){ lineTo( x1, y1 ); return; }

  float dx = ( x1-x0 )/3, dy = ( y1-y0 )/3;
  float ax = x0+dx, ay = y0+dy, bx = x1-dx, by = y1-dy;
  float px = ax+dx/2-dy*0.866, py = ay+dy/2+dx*0.866;
  level--;
  koch( x0, y0, ax, ay, level );
  koch( ax, ay, px, py, level );
  koch( px, py, bx, by, level );
  koch( bx, by, x1, y1, level );
}

void snowflake()
{
  for( byte i=0; i<2; i++ )                   // One inside of the other
  {
    float r = i ? 38 : 72;
    float x[4], y[4];
    for( byte j=0; j<4; j++ ){ x[j] = 100+r*sin( j*TWO_PI/3 ); y[j] = 76+r*cos( j*TWO_PI/3 ); }
    goTo( x[0], y[0] );
    for( byte j=0; j<3; j++ ) koch( x[j], y[j], x[j+1], y[j+1], 3 );
  }
}

void surface()                                // 3D surface. Lines hidden by the hill are not drawn
{
  const byte N = 121;
  static byte top[N];                         // Highest point drawn in each column: half mm
  memset( top, 0, N );

  for( byte row=0; row<27 && !stop; row++ )
  {
    bool visible = false;
    for( byte i=0; i<N && !stop; i++ )
    {
      byte  c = row&1 ? N-1-i : i;            // Go and come back
      float u = ( c-60 )/60.0*12, v = ( row-13 )/13.0*12;
      float r = sqrt( u*u+v*v );
      float z = r < 0.01 ? 1 : sin( r )/r;
      float x = 10+c*1.5;
      float y = 26+row*2.8+z*48;
      bool  see = y*2 >= top[c];
      if( see )
      {
        top[c] = min( y*2, 255 );
        if( visible ) lineTo( x, y );
        else          goTo( x, y );
      }
      visible = see;
    }
  }
}

void draw( byte n )
{
  newPaper();
  drawing = true;
  switch( n ){
    case 0:
      writeText( "SIMULIDE" );
      spirograph( 100, 58, 50, 5, 12, 0.55 );
      break;
    case 1: spirograph( 100, 76, 70, 33, 80, 0.4 ); break;
    case 2: surface();   break;
    case 3: snowflake(); break;
  }
  goTo( 0, 0 );                               // Don't hide the drawing
  setPen( false );
  nextLine = HEIGHT;                          // Text goes to a new sheet
  drawing = false;
}

// ---- Commands -------------------------------------------------------------

float number( const char* line, char letter, float now )
{
  const char* p = strchr( line, letter );
  return p ? atof( p+1 ) : now;
}

void command( char* line )
{
  char c = toupper( line[0] );

  if( c == 'N' && !line[1] ) newPaper();
  else if( c == 'G' && isDigit( line[1] ) )
  {
    for( char* p = line; *p; p++ ) *p = toupper( *p );
    float x = number( line, 'X', posX/STEPS_MM );
    float y = number( line, 'Y', posY/STEPS_MM );
    switch( atoi( line+1 ) ){
      case 0:  goTo( x, y );   break;
      case 1:  lineTo( x, y ); break;
      case 28: goHome();       break;
      default: Serial.println( F("I don't know this command") ); return;
    }
  }
  else{ writeText( line ); goTo( 0, 0 ); setPen( false ); }

  Serial.println( F("ok") );
}

void readCommands()                           // A command ends with the line, or when nothing else arrives
{
  static char line[32];
  static byte n = 0;

  readSerial();
  while( first != last )
  {
    char c = received[first];
    first = ( first+1 )%SIZE;
    if( c != '\n' && c != '\r' )
    {
      line[n++] = c;
      if( n < sizeof( line )-1 ) continue;
    }
    if( n == 0 ) continue;
    line[n] = 0;
    n = 0;
    command( line );
    return;
  }
  if( n && millis()-lastTime > 50 )
  {
    line[n] = 0;
    n = 0;
    command( line );
  }
}

void setup()
{
  pinMode( STEP_X, OUTPUT );
  pinMode( STEP_Y, OUTPUT );
  pinMode( DIR_X,  OUTPUT );
  pinMode( DIR_Y,  OUTPUT );
  pinMode( PAPER,  OUTPUT );
  pinMode( ENABLE, OUTPUT );
  pinMode( BUTTON, INPUT_PULLUP );
  digitalWrite( ENABLE, LOW );                // Motors on

  pen.attach( PEN, 1000, 2000 );
  penIsDown = true;
  setPen( false );

  Serial.begin( 115200 );
  Serial.println( F("Type something and I will write it") );

  goHome();
  draw( 0 );
}

void loop()
{
  static byte n = 0;

  if( !digitalRead( BUTTON ) )
  {
    stop = false;
    delay( 20 );
    while( !digitalRead( BUTTON ) ){;}        // Wait for release
    delay( 20 );
    n = ( n+1 )%4;
    draw( n );
  }
  stop = false;
  readCommands();
}
