/*
  Snake: SimulIDE example for the PCF8833 display (Nokia 6100).

  Move the snake with the joystick and eat the apples.
  Don't touch the walls or yourself!

  The board is a grid of cells. Each cell of the snake knows where the next one is,
  so only the head and the tail must be drawn in each step.

  Library: Ucglib.
*/
#include <SPI.h>
#include <Ucglib.h>

const int PIN_Y     = A0;    // Joystick
const int PIN_X     = A1;
const int PIN_SOUND = 3;
const int PIN_RST   = 8;
const int PIN_CS    = 10;    // DI: 11, CK: 13

const int CELL    = 6;       // Cell size in pixels
const int COLUMNS = 22;
const int ROWS    = 20;
const int TOP     = 12;      // Score is above the board
const int SIZE    = 132;     // Display size

const int SLOW = 170;        // Time of each step in ms, at start
const int FAST = 90;         // Fastest

enum cell_t { EMPTY, UP, RIGHT, DOWN, LEFT, APPLE };   // UP to LEFT: snake going there

Ucglib_PCF8833_16x132x132_HWSPI screen( PIN_CS, PIN_RST );

byte board[COLUMNS][ROWS];
int  headX, headY;
int  tailX, tailY;
byte direction;              // Last step
byte nextDirection;          // From joystick
int  length, score, best = 0;
bool playing;
unsigned long nextStep;

void moveTo( byte dir, int &x, int &y )
{
  if     ( dir == UP    ) y--;
  else if( dir == DOWN  ) y++;
  else if( dir == LEFT  ) x--;
  else if( dir == RIGHT ) x++;
}

byte readJoystick()          // EMPTY if it is in the center
{
  int x = analogRead( PIN_X )-512;
  int y = analogRead( PIN_Y )-512;

  if( abs( x ) < 200 && abs( y ) < 200 ) return EMPTY;
  if( abs( x ) > abs( y ) ) return x > 0 ? RIGHT : LEFT;
  return y > 0 ? DOWN : UP;
}

void clearCell( int x, int y )
{
  screen.setColor( 0, 0, 0 );
  screen.drawBox( x*CELL, TOP + y*CELL, CELL, CELL );
}

// Snake cells have a gap of 1 pixel: draw also the part that joins the next one
void drawBody( int x, int y, byte dir )
{
  int left = x*CELL;
  int top  = TOP + y*CELL;
  screen.setColor( 0, 190, 60 );
  screen.drawBox( left, top, CELL-1, CELL-1 );
  if( dir == RIGHT ) screen.drawBox( left+CELL-1, top, 1, CELL-1 );
  if( dir == DOWN  ) screen.drawBox( left, top+CELL-1, CELL-1, 1 );
  if( dir == LEFT  ) screen.drawBox( left-1, top, 1, CELL-1 );
  if( dir == UP    ) screen.drawBox( left, top-1, CELL-1, 1 );
}

void drawHead( bool alive )
{
  int left = headX*CELL;
  int top  = TOP + headY*CELL;
  if( alive ) screen.setColor( 170, 255, 60 );
  else        screen.setColor( 255, 60, 60 );
  screen.drawBox( left, top, CELL-1, CELL-1 );

  screen.setColor( 0, 0, 0 );                          // Eyes
  if( direction == UP || direction == DOWN ){
    int y = direction == UP ? top+1 : top+3;
    screen.drawPixel( left+1, y );
    screen.drawPixel( left+3, y );
  }else{
    int x = direction == LEFT ? left+1 : left+3;
    screen.drawPixel( x, top+1 );
    screen.drawPixel( x, top+3 );
  }
}

void newApple()
{
  int x, y;
  do {                                                 // Look for an empty cell
    x = random( COLUMNS );
    y = random( ROWS );
  } while( board[x][y] != EMPTY );

  board[x][y] = APPLE;
  int left = x*CELL;
  int top  = TOP + y*CELL;
  screen.setColor( 255, 40, 40 );
  screen.drawBox( left,   top+2, 5, 2 );
  screen.drawBox( left+1, top+1, 3, 4 );
  screen.setColor( 120, 220, 60 );                     // Leaf
  screen.drawPixel( left+3, top );
}

void drawScore()
{
  screen.setColor( 0, 255, 255, 255 );                 // Text
  screen.setColor( 1, 0, 0, 0 );                       // Behind the text
  screen.setPrintPos( 1, 9 );
  screen.print( score );
  screen.setColor( 0, 120, 120, 120 );
  screen.setPrintPos( 76, 9 );
  screen.print( F("BEST ") );
  screen.print( best );
}

void drawText( int y, const char* text )               // Centered
{
  screen.setPrintPos( ( SIZE-screen.getStrWidth( text ) )/2, y );
  screen.print( text );
}

void showMessage( const char* line1, const char* line2 )
{
  screen.setColor( 0, 60, 120 );
  screen.drawBox( 16, 52, 100, 36 );
  screen.setColor( 0, 255, 230, 0 );
  screen.setColor( 1, 0, 60, 120 );
  drawText( 67, line1 );
  screen.setColor( 0, 255, 255, 255 );
  drawText( 81, line2 );
}

void waitForJoystick()
{
  while( readJoystick() != EMPTY );                    // First release it...
  while( readJoystick() == EMPTY );                    // ...then move it
}

void newGame()
{
  screen.setColor( 0, 0, 0 );
  screen.drawBox( 0, 0, SIZE, SIZE );
  screen.setColor( 80, 80, 80 );
  screen.drawHLine( 0, TOP-1, SIZE );
  memset( board, EMPTY, sizeof(board) );

  score  = 0;
  length = 3;
  direction = nextDirection = RIGHT;
  tailX = 4;
  headX = tailX+length-1;
  headY = tailY = ROWS/2;
  for( int x=tailX; x<=headX; x++ ) board[x][headY] = RIGHT;
  for( int x=tailX; x< headX; x++ ) drawBody( x, headY, RIGHT );
  drawHead( true );
  drawScore();
}

void gameOver( const char* text )
{
  playing = false;
  drawHead( false );
  tone( PIN_SOUND, 130, 600 );
  if( score > best ) best = score;
  drawScore();
  delay( 1000 );
  showMessage( text, "Move to play" );
}

void step()
{
  // It can't turn back
  bool back = ( nextDirection == UP    && direction == DOWN  )
           || ( nextDirection == DOWN  && direction == UP    )
           || ( nextDirection == LEFT  && direction == RIGHT )
           || ( nextDirection == RIGHT && direction == LEFT  );
  if( !back ) direction = nextDirection;

  int x = headX, y = headY;
  moveTo( direction, x, y );
  if( x < 0 || x >= COLUMNS || y < 0 || y >= ROWS ){ gameOver( "GAME OVER" ); return; }

  bool eat = board[x][y] == APPLE;
  if( !eat ){                                          // Tail goes first, to leave its place
    byte dir = board[tailX][tailY];
    board[tailX][tailY] = EMPTY;
    clearCell( tailX, tailY );
    moveTo( dir, tailX, tailY );
    drawBody( tailX, tailY, board[tailX][tailY] );     // The join was in the other cell
  }
  if( board[x][y] != EMPTY && !eat ){ gameOver( "GAME OVER" ); return; }

  board[headX][headY] = direction;                     // The old head is now body
  drawBody( headX, headY, direction );
  headX = x;
  headY = y;
  board[x][y] = direction;
  drawHead( true );

  if( eat ){
    length++;
    score++;
    tone( PIN_SOUND, 880, 60 );
    drawScore();
    if( length == COLUMNS*ROWS ) gameOver( "YOU WIN!" );
    else                         newApple();
  }
}

void setup()
{
  screen.begin( UCG_FONT_MODE_SOLID );
  screen.setFont( ucg_font_6x10_tr );
  newGame();
  showMessage( "SNAKE", "Move to play" );
}

void loop()
{
  if( !playing ){
    waitForJoystick();
    randomSeed( micros() );
    newGame();
    newApple();
    playing = true;
  }
  byte joystick = readJoystick();
  if( joystick != EMPTY ) nextDirection = joystick;

  if( millis() < nextStep ) return;
  nextStep = millis() + max( FAST, SLOW-score*3 );     // Faster with each apple
  step();
}
