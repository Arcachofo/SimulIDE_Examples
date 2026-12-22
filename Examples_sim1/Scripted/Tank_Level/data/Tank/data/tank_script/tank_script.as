
IoPort@ levelPort = component.getPort("PORTL");

const uint8 Empty  = 0b01111;
const uint8 Level1 = 0b10111;
const uint8 Level2 = 0b11011;
const uint8 Level3 = 0b11101;
const uint8 Full   = 0b11110;
const uint8 NC     = 0b11111;

uint8 m_level;

void setup()
{
    print("Tank init");
}

void reset()
{
    print("resetting Tank"); 
    
    m_level = Empty;
    
    levelPort.setPinMode( 3 );  // Output
    levelPort.setOutState( m_level );
}

void setLinkedValue( double v, int i ) // called from Dial
{
    //print("Level = " + v );
    
    if     ( v > 990 )            m_level = Full;
    else if( v > 740 && v < 760 ) m_level = Level3;
    else if( v > 490 && v < 510 ) m_level = Level2;
    else if( v > 240 && v < 260 ) m_level = Level1;
    else if( v <  10 )            m_level = Empty;
    else                          m_level = NC;
    
    levelPort.setOutState( m_level );
    
    v = v*130/1000;
    string valStr = ""+int(v);
    component.setPropStr( 0, "V_size", valStr );
    
    
    //valStr = component.getPropStr( 0, "boardPos" );
    //print("pos = " + valStr );
    //int cIndex = valStr.findFirst(",");
    //int size   = valStr.length();
    //string widthStr  = valStr.substr( 0, cIndex );
    //string heightStr = valStr.substr( cIndex+1, size-cIndex );
    //float height = parseFloat( heightStr );
    
    // Adjust Position, pos = 60,144
    int posY = int(144-v/2);
    valStr = "60,"+posY;
    component.setPropStr( 0, "Pos", valStr );
    
    posY = int(144-v-5);
    valStr = "30,"+posY;
    component.setPropStr( 1, "Pos", valStr );

}
