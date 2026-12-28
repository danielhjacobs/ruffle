This fixture exercises the AVM1 rewind reactivation path, not merely reuse
of a child that was never marked removed.

The frame-1 child has an ActionScript `onUnload` handler, so removing it
from frame 2 is delayed. During the first `onUnload`, the test restores the
pending instance to its original timeline depth with `swapDepths`, then
rewinds the parent to frame 1. That makes the final `PlaceObject2` resolve
to the same pending MovieClip, which must be reactivated and receive
`onLoad`.

The test retains the original MovieClip reference and a dynamic marker, then
checks both after reactivation. It immediately advances to frame 2 again
inside the same `onUnload` callback, before the delayed-removal cleanup can
clear the unload-event guard. A second `onUnload` proves that reactivation
reset the guard on the same instance.
