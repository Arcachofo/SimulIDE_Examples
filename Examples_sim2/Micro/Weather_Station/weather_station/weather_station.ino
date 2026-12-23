/* Weather Station - SimulIDE example

   I2C bus:    LCD 20x4 (AIP31068) and real time clock (DS1307)
   1-Wire bus: 2 thermometers (DS18B20) on the same wire, each one has its own address
   DHT22:      temperature and humidity inside
   LDR:        day or night
*/
#include <Wire.h>
#include <LiquidCrystal_AIP31068_I2C.h>
#include <OneWire.h>
#include <DHT.h>

const byte PIN_1WIRE = 2, PIN_BUTTON = 3, PIN_DHT = 4, PIN_SQW = 7, PIN_FROST = 9, PIN_LIGHT = A0;
const byte RTC = 0x68;

// Same addresses as property "ROM" of each DS18B20
const byte OUTSIDE[8] = { 0x28,0x11,0x22,0x33,0x44,0x00,0x00,0x66 };
const byte SOIL[8]    = { 0x28,0x21,0x22,0x33,0x44,0x00,0x00,0x8B };

LiquidCrystal_AIP31068_I2C lcd( 0x3E, 20, 4 );
OneWire wire( PIN_1WIRE );
DHT dht( PIN_DHT, DHT22 );

float tOut = NAN, tSoil = NAN, tMin = NAN, tMax = NAN;
float history[8];           // Last temperatures outside, for the graph
byte  samples = 0, seconds = 0;

void writeRtc( byte reg, byte value )
{
  Wire.beginTransmission( RTC );
  Wire.write( reg );
  Wire.write( value );
  Wire.endTransmission();
}

void startConversion()      // All thermometers measure at the same time: it takes 750 ms
{
  wire.reset();
  wire.skip();
  wire.write( 0x44 );
}

float readThermometer( const byte* address )
{
  byte data[9];
  if( !wire.reset() ) return NAN;
  wire.select( address );
  wire.write( 0xBE );
  for( byte i=0; i<9; i++ ) data[i] = wire.read();
  if( OneWire::crc8( data, 8 ) != data[8] ) return NAN;
  return (int16_t)( data[1]<<8 | data[0] )/16.0;
}

void printLine( byte row, const char* text ) // Always write the 20 characters: erases the old ones
{
  lcd.setCursor( 0, row );
  byte i = 0;
  for( ; i<20 && text[i]; i++ ) lcd.write( (byte)text[i] );
  for( ; i<20; i++ ) lcd.write( ' ' );
}

void temperature( char* out, float t )       // 6 characters: "-12.5" + degree symbol
{
  if( isnan( t ) ) strcpy( out, " ----" );
  else             dtostrf( t, 5, 1, out );
  strcat( out, "\xDF" );
}

void showClock()
{
  static const char days[]   = "MonTueWedThuFriSatSun";
  static const char months[] = "JanFebMarAprMayJunJulAugSepOctNovDec";
  char line[24];
  byte r[7];

  Wire.beginTransmission( RTC );
  Wire.write( 0 );
  Wire.endTransmission();
  Wire.requestFrom( RTC, (byte)7 );
  for( byte i=0; i<7; i++ ) r[i] = Wire.read();

  byte day   = constrain( r[3], 1, 7 )-1;
  byte month = constrain( (r[5]>>4)*10+(r[5]&15), 1, 12 )-1;
  sprintf( line, "%.3s %2x %.3s  %02x:%02x:%02x", days+day*3, r[4], months+month*3, r[2], r[1], r[0] );
  printLine( 0, line );
}

void showGraph()            // 8 bars, from the lowest to the highest temperature
{
  float low = history[0], high = history[0];
  for( byte i=1; i<samples; i++ ){ low = min( low, history[i] ); high = max( high, history[i] ); }

  lcd.setCursor( 12, 3 );
  for( byte i=0; i<samples; i++ )
    lcd.write( (byte)( high-low < 0.5 ? 0 : round( 7*( history[i]-low )/( high-low ) ) ) );
}

void setup()
{
  pinMode( PIN_BUTTON, INPUT_PULLUP );
  pinMode( PIN_FROST, OUTPUT );

  lcd.init();
  for( byte level=0; level<8; level++ ) // Characters for the graph: bars of 1 to 8 dots
  {
    byte bar[8];
    for( byte row=0; row<8; row++ ) bar[row] = ( 7-row <= level ) ? 0b11111 : 0;
    lcd.createChar( level, bar );
  }
  dht.begin();
  startConversion();
  delay( 750 );                         // First measurement: before this, the thermometers say 85 °C
  writeRtc( 7, 0x10 );                  // SQW output: 1 pulse per second
  printLine( 1, "  Weather  Station" );
}

void loop()
{
  static bool last = true;              // Wait for next second: falling edge of SQW
  bool sqw = digitalRead( PIN_SQW );
  bool edge = last && !sqw;
  last = sqw;
  if( !edge ) return;

  tOut  = readThermometer( OUTSIDE );
  tSoil = readThermometer( SOIL );
  startConversion();                    // Ready for the next second

  if( !isnan( tOut ) )
  {
    if( isnan( tMin ) || tOut < tMin ) tMin = tOut;
    if( isnan( tMax ) || tOut > tMax ) tMax = tOut;
    if( seconds%3 == 0 )                // Graph: 1 bar each 3 seconds
    {
      if( samples == 8 ) memmove( history, history+1, 7*sizeof( float ) );
      else               samples++;
      history[samples-1] = tOut;
    }
  }
  bool frost = tOut <= 0;
  bool night = analogRead( PIN_LIGHT ) < 512; // Half of 5 V: about 285 Lux
  digitalWrite( PIN_FROST, frost );

  showClock();

  char line[32], t1[8], t2[8];
  temperature( t1, dht.readTemperature() );       // The library reads the sensor each 2 seconds
  float humidity = dht.readHumidity();
  if( isnan( humidity ) ) humidity = 0;
  sprintf( line, "In  %s %3d%% %s", t1, (int)( humidity+0.5 ), night ? "Dark" : "Day" );
  printLine( 1, line );

  if( digitalRead( PIN_BUTTON ) == LOW )
  {
    temperature( t1, tMin );
    temperature( t2, tMax );
    sprintf( line, "Min %s Max%s", t1, t2 );
  }else{
    temperature( t1, tOut );
    sprintf( line, "Out %s %s", t1, frost ? "FROST!" : "" );
  }
  printLine( 2, line );

  temperature( t1, tSoil );
  sprintf( line, "Soil%s", t1 );
  printLine( 3, line );
  showGraph();

  seconds++;
}
