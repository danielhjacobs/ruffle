This fixture covers a timeline-placed AVM1 MovieClip removed by
RemoveObject2 while its parent timeline is advanced. The pending clip's
onUnload handler rewinds the parent to the preceding frame.

The target is given script state, a script-created nested child, and a native
transform before removal. The test records the object while onUnload is still
running, then checks the target at the same timeline path after the pending
removal has completed. Flash Player 32 constructs a fresh timeline instance:
the custom marker and nested child are gone and the native transform is back
at the symbol placement transform. The pending object's onUnload is delivered
once.

The target lookup inside onUnload is deliberately not treated as proof of
identity: the old pending object is still available while its unload callback
runs. Nor is MovieClip equality used as an identity assertion, because AVM1
MovieClip equality is path-based.

This is specifically the RemoveObject2 / delayed-unload case. It is distinct
from explicit unloadMovie() followed by a parent rewind, which preserves the
native display object and is covered by unload_movie_rewind_native_state.
