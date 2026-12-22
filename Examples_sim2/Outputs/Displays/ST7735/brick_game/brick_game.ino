/*
  Brick game: SimulIDE example for the ST7735 display.

  Move the paddle with the dial and break all the bricks.
  START button: throw the ball.

  Only the parts that move are drawn again, so the game is fast.

  Libraries: Adafruit ST7735, Adafruit GFX, Adafruit BusIO.
*/
#include <SPI.h>
#include <Adafruit_GFX.h>
#include <Adafruit_ST7735.h>

const int PIN_START = 2;
const int PIN_SOUND = 3;
const int PIN_RST   = 8;
const int PIN_DC    = 9;
const int PIN_CS    = 10;    // DI: 11, CK: 13
const int PIN_DIAL  = A0;

const int WIDTH    = 128;    // Display size
const int HEIGHT   = 160;
const int TOP      = 12;     // Score is above this line

const int COLUMNS  = 8;
const int ROWS     = 5;
const int BRICK_W  = 16;
const int BRICK_H  = 8;
const int BRICKS_Y = 26;     // Top of the wall

const int PADDLE_W = 26;
const int PADDLE_H = 4;
const int PADDLE_Y = 150;
const int BALL     = 4;      // Ball size

const unsigned long STEP_MS = 20;   // 50 steps per second

const uint16_t BLACK  = 0x0000;
const uint16_t WHITE  = 0xFFFF;
const uint16_t GREY   = 0x528A;
const uint16_t CYAN   = 0x07FF;
const uint16_t YELLOW = 0xFFE0;
const uint16_t COLORS[ROWS] = { 0xF9A6, 0xFC60, 0xFEA0, 0x3E89, 0x3C9F };

Adafruit_ST7735 tft( PIN_CS, PIN_DC, PIN_RST );

enum state_t { WAITING, PLAYING, GAME_OVER };
state_t state;

byte  wall[ROWS];            // One bit per brick
int   bricks;                // Bricks left
int   score, best = 0;
int   lives, level;
int   paddleX;
float ballX, ballY;          // Ball position (top left corner)
float speedX, speedY;        // Pixels per step
float speed;
int   drawnX, drawnY;        // Ball position in the display
unsigned long nextStep;

void drawBrick( int row, int col, uint16_t color )
{
  tft.fillRect( col*BRICK_W, BRICKS_Y + row*BRICK_H, BRICK_W-1, BRICK_H-1, color );
}

void drawScore()
{
  tft.setTextColor( WHITE, BLACK );
  tft.setCursor( 2, 2 );
  tft.print( score );
  tft.setTextColor( GREY, BLACK );
  tft.setCursor( 44, 2 );
  tft.print( F("BEST ") );
  tft.print( best );
  for( int i=0; i<3; i++ )
    tft.fillRect( WIDTH-8-i*8, 3, 5, 5, i < lives ? CYAN : BLACK );
}

void showMessage( const __FlashStringHelper* text, uint16_t color )
{
  int length = strlen_P( (PGM_P)text );
  tft.setTextColor( color, BLACK );
  tft.setCursor( ( WIDTH-length*6 )/2, 100 );
  tft.print( text );
}

void clearMessage() { tft.fillRect( 0, 100, WIDTH, 8, BLACK ); }

void drawBall( int x, int y )
{
  tft.fillRect( drawnX, drawnY, BALL, BALL, BLACK );
  tft.fillRect( x, y, BALL, BALL, WHITE );
  drawnX = x;
  drawnY = y;
}

void movePaddle()
{
  int x = map( analogRead( PIN_DIAL ), 0, 1023, 0, WIDTH-PADDLE_W );
  if( x == paddleX ) return;

  int moved = min( abs( x-paddleX ), PADDLE_W );      // Erase only what is not covered
  if( x > paddleX ) tft.fillRect( paddleX, PADDLE_Y, moved, PADDLE_H, BLACK );
  else              tft.fillRect( paddleX+PADDLE_W-moved, PADDLE_Y, moved, PADDLE_H, BLACK );

  tft.fillRect( x, PADDLE_Y, PADDLE_W, PADDLE_H, CYAN );
  paddleX = x;
}

void newBall()                                        // Ball waits on the paddle
{
  state = WAITING;
  ballY = PADDLE_Y-BALL-1;
  showMessage( F("PRESS START"), YELLOW );
}

void newWall()
{
  drawBall( drawnX, PADDLE_Y-BALL-1 );                // Take the ball out of the wall
  bricks = ROWS*COLUMNS;
  for( int row=0; row<ROWS; row++ ){
    wall[row] = 0xFF;
    for( int col=0; col<COLUMNS; col++ ) drawBrick( row, col, COLORS[row] );
  }
  speed = 2.2 + level*0.4;                            // Each level is faster
}

void newGame()
{
  score = 0;
  lives = 3;
  level = 0;
  tft.fillRect( 0, 0, WIDTH, TOP-1, BLACK );
  clearMessage();
  drawScore();
  newWall();
  newBall();
}

// Break the brick at this point. Returns false if there is no brick
bool hitBrick( int x, int y )
{
  if( y < BRICKS_Y ) return false;
  int row = (y-BRICKS_Y)/BRICK_H;
  int col = x/BRICK_W;
  if( row >= ROWS || col >= COLUMNS || !bitRead( wall[row], col ) ) return false;

  bitClear( wall[row], col );
  drawBrick( row, col, BLACK );
  bricks--;
  score += (ROWS-row)*10;                             // Higher bricks: more points
  drawScore();
  tone( PIN_SOUND, 900-row*100, 40 );
  return true;
}

bool ballHitsBrick()                                  // Check the 4 corners of the ball
{
  int x = ballX, y = ballY;
  return hitBrick( x,        y )
      || hitBrick( x+BALL-1, y )
      || hitBrick( x,        y+BALL-1 )
      || hitBrick( x+BALL-1, y+BALL-1 );
}

void loseBall()
{
  lives--;
  tone( PIN_SOUND, 130, 400 );
  if( score > best ) best = score;
  drawScore();
  if( lives > 0 ) newBall();
  else{
    state = GAME_OVER;
    showMessage( F("GAME OVER"), COLORS[0] );
  }
}

void moveBall()
{
  ballX += speedX;                                    // First left and right...
  if( ballX < 0 || ballX > WIDTH-BALL ){
    ballX  = constrain( ballX, 0, WIDTH-BALL );
    speedX = -speedX;
    tone( PIN_SOUND, 300, 15 );
  }
  if( ballHitsBrick() ){ ballX -= speedX; speedX = -speedX; }

  ballY += speedY;                                    // ...then up and down
  if( ballY < TOP ){
    ballY  = TOP;
    speedY = -speedY;
    tone( PIN_SOUND, 300, 15 );
  }
  if( ballHitsBrick() ){ ballY -= speedY; speedY = -speedY; }

  bool touchesPaddle = ballY+BALL >= PADDLE_Y && ballY < PADDLE_Y
                    && ballX+BALL >  paddleX  && ballX < paddleX+PADDLE_W;

  if( speedY > 0 && touchesPaddle ){
    // The place where it hits the paddle decides the direction: -1 left, 1 right
    float place = ( ballX+BALL/2 - (paddleX+PADDLE_W/2) )/( PADDLE_W/2+BALL/2 );
    speedX =  speed*sin( place );
    speedY = -speed*cos( place );
    ballY  = PADDLE_Y-BALL-1;
    tone( PIN_SOUND, 440, 30 );
  }
}

bool startPressed()                                   // True once each time it is pressed
{
  static bool last = false;
  bool now = !digitalRead( PIN_START );
  bool press = now && !last;
  last = now;
  return press;
}

void setup()
{
  pinMode( PIN_START, INPUT_PULLUP );
  tft.initR( INITR_BLACKTAB );
  tft.setRotation( 2 );                               // Pins at the bottom
  tft.fillScreen( BLACK );
  tft.drawFastHLine( 0, TOP-1, WIDTH, GREY );

  paddleX = -PADDLE_W;
  newGame();
}

void loop()
{
  if( millis() < nextStep ) return;
  nextStep = millis() + STEP_MS;

  movePaddle();
  bool start = startPressed();

  if( state == WAITING ){
    ballX = paddleX + (PADDLE_W-BALL)/2;              // Ball goes with the paddle
    if( start ){
      clearMessage();
      speedX = speed*0.5;
      speedY = -speed*0.87;
      state  = PLAYING;
    }
  }
  else if( state == PLAYING ){
    moveBall();
    if( ballY > HEIGHT-BALL ) loseBall();
    else if( bricks == 0 ){                           // Next level
      level++;
      tone( PIN_SOUND, 1200, 300 );
      newWall();
      newBall();
    }
  }
  else if( start ) newGame();                         // Game over: play again

  int x = ballX, y = ballY;
  if( state != GAME_OVER && ( x != drawnX || y != drawnY ) ) drawBall( x, y );
}
