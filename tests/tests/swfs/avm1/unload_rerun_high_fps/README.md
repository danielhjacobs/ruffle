This test reproduces the high-frame-rate unloadMovie frame-1 replay case
reported in the AVM1 channel.

The SWF has a 127 FPS root timeline and an exported three-frame MovieClip.
Each frame's DoAction is compiled from ActionScript with Rascal. Frame 3
calls unloadMovie() on itself. Flash Player should not execute frame 1 again
after that unload request.

The uploaded reproducer is 250 FPS. The SWF assembler's signed 8.8 frame-rate
type cannot encode 250, so this source-generated equivalent uses 127 FPS,
the highest representable near-maximum integer frame rate. The original
250-FPS binary was tested separately against the PR base and head.

The SWF structure is written in test.swfasm because Rascal's script compiler
produces a single-frame root movie; SWFASM supplies the sprite timeline and
export while Rascal compiles every ActionScript block.
