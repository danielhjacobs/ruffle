This fixture exercises the AVM1 rewind reactivation path, not merely reuse
of a child that was never marked removed.

The timeline child is placed at SWF depth 16385, which is AVM1 depth 1.
Its `onUnload` handler makes removal delayed. During that first callback,
the clip is at the temporary negative depth used for pending removals. The
test creates a placeholder at the child's original positive AVM1 depth and
swaps the pending clip with it, putting the exact pending instance back at
SWF depth 16385 without clearing its pending-removal flag.

The parent then rewinds to frame 1. Its final `PlaceObject2` finds the
retained MovieClip at the same depth, allowing the rewind reactivation path
to clear the removal flags and dispatch `onLoad`. The test retains the
original MovieClip reference and a dynamic marker, and checks both after
reactivation.

Finally, the test immediately advances to frame 2 again inside the first
`onUnload` callback, before the delayed-removal cleanup can clear the
unload-event guard. A second `onUnload` proves that reactivation reset the
guard on the same instance.
