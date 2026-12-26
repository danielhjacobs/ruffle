This fixture preserves the original 385-byte SWF supplied with the report about
frame 1 being replayed after `unloadMovie()`.

The SWF is version 8 and runs at 250 FPS. It exports a three-frame clip named
`clip`; its frame actions trace `clip frame 1`, `clip frame 2`, and
`clip frame 3`, with the third frame calling `this.unloadMovie()`. The root
timeline also traces its `onEnterFrame` callbacks.

The binary is checked in directly rather than recompiled from ActionScript so
the original timeline, frame rate, and AVM1 bytecode are preserved exactly.
The conformance workflow runs this same SWF in Flash Player 32 and Ruffle.
