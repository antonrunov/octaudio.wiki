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

# load_sample( filename )

function load_sample( filename )
  if ! exist( filename, "file" )
    error( "file %s does not exist", filename );
  end

  [dir, name, ext] = fileparts( filename );
  if ! exist( "basename", "var" )
    basename = name;
  end
  if ! strcmp( ext, "wav" )
    tmpnm = strcat( tmpnam(), ".wav" );
    cleanup = onCleanup( @() unlink( tmpnm ) );
    cmd = sprintf( 'sox "%s" -b16 "%s"', filename, tmpnm );
    if( 0 == system( cmd ) )
      filename = tmpnm;
    else
      error( "sox failed" );
    end
  end

  [ x, fs ] = wavread( filename );
  c = size(x)(2);

  ids = oca_group_getcontext( "inputs" );
  if ! isempty( ids )
    oca_track_remove( ids );
  end

  ids = oca_group_getcontext( "outputs" );
  if ! isempty( ids )
    oca_track_remove( ids );
  end
  oca_data_clear( {"peak level" "peak smoothed" "rms level" "rms envelop" "gain"} );

  oca_group_setprop( "name", name );
  ids = {};
  oca_group_setcontext( "inputs", ids );
  oca_group_setcontext( "outputs", ids );
  for ch = 1:c
    ids{ch} = oca_track_add( sprintf( "%s [%d]", name, ch ), fs );
    oca_group_setcontext( "inputs", ids );
    oca_track_move( ch, ids{ch} );
    oca_data_set( 0, x(:,ch), ids{ch} );
  end

  if 2 == length(ids)
    oca_track_setprop( "stereo_pan", -1, ids{1} );
    oca_track_setprop( "stereo_pan", 1, ids{2} );
  end

endfunction
