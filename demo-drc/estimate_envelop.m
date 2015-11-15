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

# estimate_envelop( window_duration = 2.0 )
#
#   window_duration: length of the averaging window, seconds

function estimate_envelop( window_duration = 2.0 )
  N = round( window_duration / 2 * oca_track_getprop( "rate", "rms level" ) );
  w = hamming(2*N+1);
  x = vec( oca_data_get( "all" , "rms level") );
  x1 = buffer( [zeros(N,1)-1e-6; x; zeros(N-1,1)-1e-6 ], 2*N+1, 2*N, 'nodelay' ) .* w;
  idx = nthargout( 2, @max, x1 );
  idx += ( 0:length(idx)-1 ) - N;

  idx = unique( [idx, length(x)] );
  x(end) = x(idx(end-1));
  
  outputs = oca_group_getcontext( "outputs" );
  if ! isempty( outputs )
    oca_data_clear( outputs );
  end
  oca_data_clear( "gain" );

  ctl_sr = oca_track_getprop( "rate", "rms level" );
  id_envelop = check_track( "rms envelop" );
  oca_track_setprop( struct( "rate", ctl_sr, "abs_value", true, "audible", false ), {id_envelop} );
  t = oca_track_getprop( "start", "rms level" );
  t + (idx-1)/ctl_sr;
  j0 = 1;
  v0 = x(idx(1));
  t = oca_data_set( t, v0, id_envelop );
  for j = idx
    if j == j0
      continue
    end
    y = diff(x(j0:j));
    v1 = x(j);
    if v0 < v1
      d = 0.2*max(y);
      delta = cumsum( max( 0, y-d ) );
      if 0 < delta(end)
      delta *= (v1 - v0 ) / delta(end);
      end
    else
      d = 0.2*min(y);
      delta = cumsum( min( 0, y-d ) );
      if 0 > delta(end)
        delta *= (v1 - v0 ) / delta(end);
      end
    end
    t = oca_data_set( t, v0 + delta, id_envelop );
    v0 = v1;
    j0 = j;
  end

  if 0 == oca_track_find( "rms" )
    id_sm = oca_track_add( "rms", {"rms envelop","rms level"} );
    oca_track_move( length( oca_group_getcontext("inputs") ) + 1, id_sm );
    oca_track_setprop( "abs_value", true, id_sm );
  end

endfunction
