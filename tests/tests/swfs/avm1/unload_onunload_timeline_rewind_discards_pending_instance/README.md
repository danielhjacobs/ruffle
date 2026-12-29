This fixture covers a timeline-placed AVM1 MovieClip removed by
RemoveObject2 while its parent timeline is advanced. The pending clip's
onUnload handler rewinds the parent to the preceding frame.

The target receives script state and a script-created nested child before
removal. During onUnload, the original pending object must still be available
to that callback. After the callback and pending removal complete, Flash
Player 32 constructs a fresh timeline instance at the restored placement:
the custom marker and nested child are gone, and onConstruct is dispatched
for the newly constructed target.

The test deliberately does not use MovieClip equality as an identity
assertion, because AVM1 MovieClip equality is path-based. It also avoids
using native transform values as an identity signal; transform restoration
is a separate behavior.

This is specifically the RemoveObject2 / delayed-unload case. It is distinct
from explicit unloadMovie() followed by a parent rewind, which preserves the
native display object and is covered by unload_movie_rewind_native_state.
