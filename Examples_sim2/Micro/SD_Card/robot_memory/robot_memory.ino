/*
  Robot with memory: SimulIDE example for the SD Card Reader.

  RECORD: the servo follows the dial, and the movement is saved in the SD card.
  PLAY:   the servo repeats the movement saved in the SD card.
  Press the same button again to stop.

  The movement is a text file (MOVES.TXT) with one angle per line.
  It stays in the card when the simulation stops.
*/
#include <SPI.h>
#include <SD.h>
#include <Servo.h>

const char FILE_NAME[] = "MOVES.TXT";

const byte PIN_RECORD  = 2;
const byte PIN_PLAY    = 3;
const byte LED_RECORD  = 6;
const byte LED_PLAY    = 7;
const byte PIN_SERVO   = 9;
const byte PIN_CARD    = 10;   // Card CS. DI: 11, DO: 12, CK: 13
const byte PIN_DIAL    = A0;

const unsigned long STEP_MS = 40;   // 25 angles per second
const int MAX_STEPS = 1500;         // Record 60 seconds max.

enum mode_t { MANUAL, RECORDING, PLAYING };
mode_t mode = MANUAL;

Servo servo;
File  file;
int   steps = 0;
unsigned long nextStep = 0;

void stopAll()
{
  if( file ) file.close();
  if( mode == RECORDING ){
    Serial.print( F("Saved angles: ") );
    Serial.println( steps );
  }
  mode = MANUAL;
}

void startRecord()
{
  SD.remove( FILE_NAME );                    // Forget old movement
  file = SD.open( FILE_NAME, FILE_WRITE );
  if( !file ) { Serial.println( F("Can't write to card") ); return; }
  steps = 0;
  mode  = RECORDING;
  Serial.println( F("Recording...") );
}

void startPlay()
{
  file = SD.open( FILE_NAME );
  if( !file || file.size() == 0 ){
    if( file ) file.close();
    Serial.println( F("Nothing recorded") );
    return;
  }
  mode = PLAYING;
  Serial.println( F("Playing...") );
}

bool pressed( byte pin, bool &last )         // True once each time button is pressed
{
  bool now = !digitalRead( pin );
  bool press = now && !last;
  last = now;
  return press;
}

void setup()
{
  Serial.begin( 9600 );
  pinMode( PIN_RECORD, INPUT_PULLUP );
  pinMode( PIN_PLAY,   INPUT_PULLUP );
  pinMode( LED_RECORD, OUTPUT );
  pinMode( LED_PLAY,   OUTPUT );
  servo.attach( PIN_SERVO, 1000, 2000 );

  if( !SD.begin( PIN_CARD ) ){
    Serial.println( F("No SD card!") );
    while( true ){                           // No card: blink both leds
      bool on = (millis()/250) % 2;
      digitalWrite( LED_RECORD, on );
      digitalWrite( LED_PLAY,   on );
    }
  }
  Serial.println( F("SD card ready") );
}

void loop()
{
  if( millis() < nextStep ) return;
  nextStep = millis() + STEP_MS;

  static bool lastRecord = false, lastPlay = false;
  bool record = pressed( PIN_RECORD, lastRecord );
  bool play   = pressed( PIN_PLAY,   lastPlay );

  if( record || play ){
    mode_t old = mode;
    stopAll();
    if     ( record && old != RECORDING ) startRecord();
    else if( play   && old != PLAYING   ) startPlay();
  }

  int angle = map( analogRead( PIN_DIAL ), 0, 1023, 0, 180 );

  if( mode == PLAYING ){
    if( !file.available() ) file.seek( 0 );  // End of movement: repeat
    angle = file.parseInt();
    while( file.available() && file.peek() < '0' ) file.read(); // Skip end of line
  }
  else if( mode == RECORDING ){
    file.println( angle );
    steps++;
    if( steps % 25 == 0 ) file.flush();      // Save to card once per second
    if( steps >= MAX_STEPS ) stopAll();
  }
  servo.write( angle );

  digitalWrite( LED_RECORD, mode == RECORDING );
  digitalWrite( LED_PLAY,   mode == PLAYING );
}
