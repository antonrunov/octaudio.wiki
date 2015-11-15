This demo illustrates Octaudio usage for developing dynamic range compression algorithm.

The demo consists of several scripts implementing different steps of the
algorithm. The scripts use the [group context](/antonrunov/octaudio/wiki/Commands#context-commands)
to store the state, so you can process several samples in different tabs independently.

- [apply_gain.m](/antonrunov/octaudio/wiki/demo-drc/apply_gain.m)
- [calc_levels.m](/antonrunov/octaudio/wiki/demo-drc/calc_levels.m)
- [check_track.m](/antonrunov/octaudio/wiki/demo-drc/check_track.m)
- [estimate_envelop.m](/antonrunov/octaudio/wiki/demo-drc/estimate_envelop.m)
- [load_sample.m](/antonrunov/octaudio/wiki/demo-drc/load_sample.m)
- [unmute.m](/antonrunov/octaudio/wiki/demo-drc/unmute.m)

Please note that the aim of this tutorial is to demonstrate the usage of Octaudio, not the DRC,
and the algorithm itself should be considered just as an example.

1. Load audio file to be processed. To load audio formats other then wav, the sox program
  is used. Multichannel audio is loaded into separate tracks.
  ```
  load_sample "sample_1.ogg"
  ```

  ![](/antonrunov/octaudio/wiki/screenshots/demo_drc_load.png)

2. Calculate peak and rms levels.
  ```
  calc_levels()
  ```

  ![](/antonrunov/octaudio/wiki/screenshots/demo_drc_levels.png)

3. Calculate envelop level.
  ```
  estimate_envelop( 2.0 )
  ```
  The argument is the averaging window length (in seconds). It can be smaller (0.3 - 1.0) for
  aggressive speech compression, or larger (5.0 - 15.0) for music.

  ![](/antonrunov/octaudio/wiki/screenshots/demo_drc_envelop.png)

4. Calculate correction gain and apply it to the input signal.
  ```
  apply_gain( 10, 0.3 )
  ```
  The first argument is the maximum gain to be applied, and the second is the
  reference RMS level. Set it to 0.4 - 0.5 for more aggressive compression. Peak levels are
  compressed additionally (with the help of "peak smoothed" track values) to prevent clipping.

  ![](/antonrunov/octaudio/wiki/screenshots/demo_drc_gain.png)

  If the max gain is omitted, the scale value of the "gain" track will be used as a max gain.

  When the time region is selected, `calc_levels()` (and all subsequent functions) will
  process the selected region only.

  ![](/antonrunov/octaudio/wiki/screenshots/demo_drc_region.png)

Of course you can listen to the original or processed tracks. The `unmute` function allows
to select the playback source.
```
  unmute input
  unmute output
```
