
IoPin@ pinI0 = component.getPin("I0");
IoPin@ pinI1 = component.getPin("I1");
IoPin@ pinI2 = component.getPin("I2");
IoPin@ pinI3 = component.getPin("I3");

bool m_changed;

void setup()
{
    print("Chrascript init ");
}

void reset()
{ 
    print("resetting Chrascript");
    
    pinI0.changeCallBack( element, true );
    pinI1.changeCallBack( element, true );
    pinI2.changeCallBack( element, true );
    pinI3.changeCallBack( element, true );
    
    m_changed = true;
}

void updateStep()
{
    if( !m_changed ) return;
    m_changed = false;
    
    updateChart( 0, pinI0.getVoltage() );
    updateChart( 1, pinI1.getVoltage() );
    updateChart( 2, pinI2.getVoltage() );
    updateChart( 3, pinI3.getVoltage() );
}

void updateChart( int block, double v )
{
    uint size = uint(v*5);
    string vStr = formatUInt( size*2 );
    //print("V0 "+volt0);
    component.setPropStr( block, "V_size", vStr );
    
    string posyStr = formatUInt( 58-size );
    string posxStr = formatUInt( 18+block*12 );
    string posStr  = posxStr+","+posyStr;
    component.setPropStr( block, "Pos", posStr );
}

void voltChanged()
{
    m_changed = true;
}