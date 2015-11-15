## Copyright 2015 Anton Runov
##
## Redistribution and use in source and binary forms, with or without
## modification, are permitted provided that the following conditions are
## met:
## 
##     (1) Redistributions of source code must retain the above copyright
##     notice, this list of conditions and the following disclaimer. 
## 
##     (2) Redistributions in binary form must reproduce the above copyright
##     notice, this list of conditions and the following disclaimer in
##     the documentation and/or other materials provided with the
##     distribution.  
##     
##     (3)The name of the author may not be used to
##     endorse or promote products derived from this software without
##     specific prior written permission.
## 
## THIS SOFTWARE IS PROVIDED BY THE AUTHOR ``AS IS'' AND ANY EXPRESS OR
## IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
## WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
## DISCLAIMED. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY DIRECT,
## INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
## (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
## SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION)
## HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT,
## STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING
## IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
## POSSIBILITY OF SUCH DAMAGE.

# apply_gain( max_gain = -1, rms_norm = 0.3 )
#
# max gain: maximum gain to be used or -1 (default) to use scale value of
#           the 'gain' track as a maximum gain

function apply_gain( max_gain = -1, rms_norm = 0.3 )
  t0 = oca_track_getprop( "start", "rms envelop" );
  dur = oca_track_getprop( "duration", "rms envelop" );
  ctl_sr = oca_track_getprop( "rate", "rms envelop" );
  
  inputs = oca_group_getcontext( "inputs" );
  audio_sr = oca_track_getprop( "rate", inputs{1} );
    
  idx = oca_track_getprop( "index", "rms" ) + 1;
  [ id_gain, gain_new ] = check_track( "gain" );
  oca_track_setprop( struct( "rate", audio_sr, "abs_value", true, "audible", false ), id_gain );
  if gain_new
    oca_track_move( idx, id_gain );
  end
  idx = oca_track_getprop( "index", "gain" ) + 1;

  outputs = oca_track_find( oca_group_getcontext( "outputs" ) );
  if length(outputs) != length(inputs)
    oca_track_remove( outputs );
    outputs = {};
    for ch = 1:length(inputs)
      outputs{ch} = oca_track_add( sprintf( "out [%d]", ch ), audio_sr );
      oca_group_setcontext( "outputs", outputs );
      oca_track_move( idx, outputs{ch} );
      idx++;
    end
    if 2 == length(outputs)
      oca_track_setprop( "stereo_pan", -1, outputs{1} );
      oca_track_setprop( "stereo_pan", 1, outputs{2} );
    end
  else
    assert( length(inputs) == length(outputs) )
    oca_data_clear( outputs );
  end

  rms_min = 0.001;
  gain = rms_norm ./ max( rms_min, oca_data_get( "all", "rms envelop" ) );
  gain = min( gain, 0.98 ./ oca_data_get( "all", "peak smoothed" ) );
  
  if -1 != max_gain
    oca_track_setprop( "scale", max_gain, id_gain );
  elseif gain_new
    max_gain = 10;
    oca_track_setprop( "scale", max_gain, id_gain );
  else
    max_gain = oca_track_getprop( "scale", id_gain );
  end
  
  gain = min( gain, max_gain );

  blocks = oca_data_listblocks( [t0,dur], inputs{1} );
  assert( [2,1] == size( blocks ) )
  assert( blocks(1) == t0 );
  len = round( blocks(2) * audio_sr );
  gain = interp1( gain, vec( linspace(1,length(gain), len ) ), "*cubic" );
  oca_data_set( t0, gain, id_gain );

  for ch = 1:length(inputs)
    oca_data_set( t0, gain .* vec( oca_data_get( [t0,dur], inputs{ch} ) ), outputs{ch} );
  end
  unmute output
  
endfunction
