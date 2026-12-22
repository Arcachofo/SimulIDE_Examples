// TANK LEVEL DISPLAY. DEFRAN22

uint8_t m_level;

#define Empty  0b11111001
#define Level1 0b00001000
#define Level2 0b01001000
#define Level3 0b01001001
#define Full   0b11110001

void setup()
{
  DDRD  = 0xFF;
  
  DDRB  = 0b00100000;
  PORTB = 0b00111111;

  m_level = Empty;
}

void loop()
{
  if     ( PINB == 0b00011110 ) m_level = Full;
  else if( PINB == 0b00011101 ) m_level = Level3;
  else if( PINB == 0b00011011 ) m_level = Level2;
  else if( PINB == 0b00010111 ) m_level = Level1;
  else if( PINB == 0b00001111 ) m_level = Empty;

  PORTD = m_level;

  PORTB = 0b00111111;
  delay(80);
  PORTB = 0b00011111;
  delay(80);
}


