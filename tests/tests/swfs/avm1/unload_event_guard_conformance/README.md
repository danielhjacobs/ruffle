This is the unload-event-guard regression test, separate from the native
MovieClip-state-preservation test.

The first explicit unloadMovie() occurs before an onUnload handler is
installed. After the unloaded child is restored by rewinding the parent
timeline, the test installs onUnload on MovieClip.prototype and unloads the
same timeline-placed child again. Flash must dispatch the newly installed
handler once. This catches a stale unload-event guard carried across the
script-state replacement/reactivation boundary.
