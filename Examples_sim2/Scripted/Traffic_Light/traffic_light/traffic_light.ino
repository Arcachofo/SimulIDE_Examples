/* Traffic Light - SimulIDE example

   A crossing with a main street and a side street.

   - The main street is green until someone needs to cross
   - Side street: green only when the sensor detects a car
   - Pedestrians: press the button and wait for the green light
   - Night: flashing yellow, but the button still works

   All the times are in milliseconds: change them and see how the traffic works.
*/
const byte BUTTON = 2, BUZZER = 3, CAR = 4, NIGHT = 5;
const byte WALK = 6, STOP = 7;
const byte MAIN_R = 8, MAIN_Y = 9, MAIN_G = 10;
const byte SIDE_R = 11, SIDE_Y = 12, SIDE_G = 13;
const byte DIGIT[4] = { A0, A1, A2, A3 };     // Number for the countdown, in binary
const byte DIGIT_OFF = A4;                    // High: countdown off
const byte WAIT_LED  = A5;

const unsigned long MAIN_MIN  = 8000;         // Main street: minimum green
const unsigned long SIDE_MIN  = 4000;         // Side street: minimum and maximum green
const unsigned long SIDE_MAX  = 10000;
const unsigned long YELLOW    = 2000;
const unsigned long ALL_RED   = 1500;         // Time to leave the crossing
const unsigned long WALK_TIME = 9000;         // Total for pedestrians
const unsigned long WALK_END  = 3000;         // Last part: flashing

enum State { MAIN_GREEN, MAIN_YELLOW, SIDE_GREEN, SIDE_YELLOW, PEDESTRIANS, CLEAR, FLASHING, WAKE_UP };
enum Turn  { MAIN, PEOPLE, SIDE };            // Order of the turns

State state;
Turn  turn;                                   // Who had the last green
unsigned long startTime;                      // When did this state start
bool request;                                 // Someone pressed the button

enum Light { RED, YEL, GRN, OFF };

void setLight( byte redPin, Light light )     // Pins: red, yellow, green
{
  // First switch on, then off: there is always a light
  if( light != OFF ) digitalWrite( redPin+light, HIGH );
  for( byte i=0; i<3; i++ ) if( i != light ) digitalWrite( redPin+i, LOW );
}

void setState( State newState )
{
  state     = newState;
  startTime = millis();

  switch( state )
  {
    case MAIN_GREEN:  turn = MAIN;   setLight( MAIN_R, GRN ); break;
    case MAIN_YELLOW:                setLight( MAIN_R, YEL ); break;
    case SIDE_GREEN:  turn = SIDE;   setLight( SIDE_R, GRN ); break;
    case SIDE_YELLOW:                setLight( SIDE_R, YEL ); break;
    case PEDESTRIANS: turn = PEOPLE; request = false;         break;
    case FLASHING:    turn = MAIN;                            break;
    case WAKE_UP:     setLight( MAIN_R, YEL ); setLight( SIDE_R, YEL ); break;
    case CLEAR:       setLight( MAIN_R, RED ); setLight( SIDE_R, RED ); break;
  }
}

void nextTurn()                               // Main -> pedestrians -> side -> main
{
  if     ( turn < PEOPLE && request )              setState( PEDESTRIANS );
  else if( turn < SIDE && digitalRead( CAR ) )     setState( SIDE_GREEN );
  else if( digitalRead( NIGHT ) == LOW )           setState( FLASHING );
  else                                             setState( MAIN_GREEN );
}

void people( unsigned long time )             // Lights, countdown and sound
{
  bool walking = state == PEDESTRIANS;
  bool ending  = walking && time >= WALK_TIME-WALK_END;
  bool green   = walking && ( !ending || time%500 < 250 );

  digitalWrite( STOP, !walking );
  digitalWrite( WALK, green );
  digitalWrite( WAIT_LED, request );

  byte seconds = walking ? ( WALK_TIME-time+999 )/1000 : 0;
  for( byte i=0; i<4; i++ ) digitalWrite( DIGIT[i], bitRead( seconds, i ) );
  digitalWrite( DIGIT_OFF, !walking );

  static unsigned long lastBeep;              // Sound for blind people: faster at the end
  if( walking && millis()-lastBeep >= ( ending ? 250 : 500 ) )
  {
    lastBeep = millis();
    tone( BUZZER, 1000, 60 );
  }
}

void setup()
{
  pinMode( BUTTON, INPUT_PULLUP );
  pinMode( NIGHT , INPUT_PULLUP );
  pinMode( CAR   , INPUT );
  for( byte pin=WALK; pin<=SIDE_G; pin++ ) pinMode( pin, OUTPUT );
  for( byte i=0; i<4; i++ ) pinMode( DIGIT[i], OUTPUT );
  pinMode( DIGIT_OFF, OUTPUT );
  pinMode( WAIT_LED , OUTPUT );

  turn = SIDE;                                // Next turn: main street
  setState( CLEAR );
}

void loop()
{
  unsigned long time = millis()-startTime;    // Time in this state

  if( digitalRead( BUTTON ) == LOW && state != PEDESTRIANS ) request = true;

  bool car   = digitalRead( CAR );
  bool night = digitalRead( NIGHT ) == LOW;

  switch( state )
  {
    case MAIN_GREEN:
      if( time >= MAIN_MIN && ( request || car || night ) ) setState( MAIN_YELLOW );
      break;
    case SIDE_GREEN:
      if( time >= SIDE_MAX || ( time >= SIDE_MIN && !car ) ) setState( SIDE_YELLOW );
      break;
    case MAIN_YELLOW:
    case SIDE_YELLOW:
    case WAKE_UP:
      if( time >= YELLOW ) setState( CLEAR );
      break;
    case PEDESTRIANS:
      if( time >= WALK_TIME ) setState( CLEAR );
      break;
    case CLEAR:
      if( time >= ALL_RED ) nextTurn();
      break;
    case FLASHING:
      setLight( MAIN_R, time%1000 < 500 ? YEL : OFF );
      setLight( SIDE_R, time%1000 < 500 ? YEL : OFF );
      if( request || !night ) setState( WAKE_UP );
      break;
  }
  people( millis()-startTime );
}
