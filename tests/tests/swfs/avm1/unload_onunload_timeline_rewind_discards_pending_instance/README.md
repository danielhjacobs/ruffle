This fixture covers a timeline-placed AVM1 MovieClip removed by
RemoveObject2 while its parent timeline is advanced. The pending clip's
onUnload handler rewinds the parent to the preceding persistent frame.

The old pending clip must remain accessible, with its script state and
script-created nested child intact, until its onUnload callback returns.
After pending removal finishes, Flash Player 32 constructs a fresh instance
at the restored timeline placement. The custom marker and nested child are
gone, and onConstruct has run for the new instance.

The test does not use MovieClip equality as an identity assertion because
AVM1 MovieClip equality is path-based. It checks the observable lifecycle
instead: state during the old callback, followed by a fresh construction
after the callback has completed.

This is the RemoveObject2 / delayed-unload case. It is distinct from explicit
unloadMovie() followed by a parent rewind, which preserves the native display
object and is covered by unload_movie_rewind_native_state.
