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

# calc_levels( block_duration_ms = 10, peak_smooth_l = 10 )

function calc_levels( block_duration_ms = 10, peak_smooth_l = 10 )
  inputs = oca_group_getcontext( "inputs" );
  assert( ! isempty( inputs ) );
  fs = oca_track_getprop( "rate", inputs{1} );
  block_size = round( fs * block_duration_ms / 1000 );
  ctl_sr = fs / block_size;
  id_peak = check_track( "peak level" );
  id_peak2 = check_track( "peak smoothed" );
  id_rms = check_track( "rms level" );
  oca_data_clear( {"rms envelop", "gain"} );
  outputs = oca_group_getcontext( "outputs" );
  if ! isempty( outputs )
    oca_data_clear( outputs );
  end

  oca_track_setprop( struct( "rate", ctl_sr, "abs_value", true, "audible", false ), {id_peak, id_rms, id_peak2} );
  if 0 == oca_group_getprop( "region_duration" )
    t_spec = "all";
    t_start = oca_track_getprop( "start", 1 );
    t_end = oca_track_getprop( "end", 1 );
  else
    t_spec = "region";
    t_start = oca_group_getprop( "region_start" );
    t_end = oca_group_getprop( "region_end" );
  end

  blocks = oca_data_listblocks( t_spec, inputs{1} );
  assert( [2,1] == size(blocks) )

  len = ceil( blocks(2)*fs / block_size );
  rms = zeros( 1, len );
  peak = zeros( 1, len );

  for id = inputs
    x = buffer( oca_data_get( t_spec, id{1} ), block_size );
    rms += meansq(x);
    peak = max( peak, max(abs(x)) );
  end

  rms = sqrt( rms / length(inputs) );
  oca_data_set( blocks(1), rms, id_rms );
  oca_data_set( blocks(1), peak, id_peak );

  # peak levels smoothing
  N = peak_smooth_l;
  w = hamming(2*N+1);
  oca_data_set( t_start, max( buffer( [zeros(1,N), peak, zeros(1,N-1) ], 2*N+1, 2*N, 'nodelay' ) .* w ), id_peak2 );

endfunction

