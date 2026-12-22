
// PinModes: undef_mode=0, input, openCo, output, source

IoPort@ inPort  = component.getPort("PORTI");
IoPort@ outPort = component.getPort("PORTO");

void setup()
{
    print("Sequencer init ");
}


void reset()
{ 
    print("resetting Sequencer"); 

    inPort.setPinMode( 1 );   // Input
    
    outPort.setPinMode( 3 );  // Output
    outPort.setOutState( 0 );
    
    // Sequence 0 : array or uint64 pairs {time, state}
    // Time in picoseconds, Port state: 1 bit per pin
    outPort.addSequence( {{0,1},{1e9,0},{1e8,1},{1e9,0}} );
    
    // Sequence 1: can be read from memory in a loop
    array<array<uint64>> sequence1(4);
    uint64 time;
    uint64 state;
    
    time  = 0;
    state = 1;
    sequence1[0] = {time,state};
    
    time  = 1e8;
    state = 0;
    sequence1[1] = {time,state};
    
    time  = 1e9;
    state = 1;
    sequence1[2] = {time,state};
    
    time  = 1e8;
    state = 0;
    sequence1[3] = {time,state};
    
    outPort.addSequence( sequence1 );
}

void updateStep()
{
    uint input = inPort.getInpState();
    
    switch( input ){
        case 1: outPort.trigger( 0 ); break;
        case 2: outPort.trigger( 1 ); break;
    }
}
