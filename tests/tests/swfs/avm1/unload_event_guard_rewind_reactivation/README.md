This fixture specifically exercises the timeline-rewind reactivation branch
for a delayed AVM1 removal.

A timeline-placed child has an onUnload handler, so removeMovieClip queues
delayed removal and marks the child pending removal. In its own delayed
onUnload handler, the child calls this.swapDepths(1) while it is still directly
accessible, then rewinds its parent to the placement frame. The test checks
that the same native clip is restored, receives onLoad, and is immediately
removed again after installing a new onUnload handler. The second unload
callback must be delivered before the first delayed-removal queue has drained.

This is intended to distinguish resetting the unload-event guard during
reactivation from simply clearing it at the end of the original delayed
removal.
