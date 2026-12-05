Note that MATLAB has the ability to read in a DSP file directly, via commands like:


        data = load ( 'mydata.dsp' );
        A = spconvert ( data );
      
