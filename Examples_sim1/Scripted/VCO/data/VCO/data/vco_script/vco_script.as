
/* Voltage Controlled Oscillator 

    This component is intended to be used inside a subcircuit
    It should be linked to a WaveGen component
    WaveGen is configured through properties added to the SubCircuit (see vco_script.mcu)
    These properties are implemented in getters and setter at the end of this file.
*/

// PinModes: undef_mode=0, input, openCo, output, source

IoPin@ inputPin  = component.getPin("In");

bool m_changed;

double m_multiplier;
string m_type;
double m_phase;
uint m_quality;
double m_semiAmpli;
double m_midVolt;

void setup()
{
    //print("VCO init ");
    m_multiplier = 1;
    m_type = "Sine";
    m_phase = 0;
    m_quality = 100;
    m_semiAmpli = 2.5;
    m_midVolt   = 0;
}

void reset()
{
    //print("resetting VCO");
    m_changed = false;
    
    inputPin.setPinMode( 1 );   // Input
    inputPin.changeCallBack( element, true ); // Register for Input Pin voltage changes
}

void updateStep()
{
    if( !m_changed ) return;
    m_changed = false;
    
    voltChanged();
}

void voltChanged()
{
    double freqHz = inputPin.getVoltage()*m_multiplier*1000;
    //print( "Freq "+freqHz );
    component.setPropStr( 0, "Freq", ""+freqHz );
}

double getMultiplier() { return m_multiplier; }

void setMultiplier( double m )
{
    m_multiplier = m;
    m_changed = true;
}

string getWaveType() { return m_type; }
void setWaveType( string t )
{
    m_type = t;
    component.setPropStr( 0, "Wave_Type", t );
}

double getPhase() { return m_phase; }
void setPhase( double f )
{
    m_phase = f;
    component.setPropStr( 0, "Phase", ""+f );
}

uint getQuality() { return m_quality; }
void setQuality( uint q )
{
    m_quality = q;
    component.setPropStr( 0, "Steps", ""+q );
}

double getSemiAmpli() { return m_semiAmpli; }
void setSemiAmpli( double s )
{
    m_semiAmpli = s;
    component.setPropStr( 0, "Semi_Ampli", ""+s );
}

double getMidVolt() { return m_midVolt; }
void setMidVolt( double m )
{
    m_midVolt = m;
    component.setPropStr( 0, "Mid_Volt", ""+m );
}