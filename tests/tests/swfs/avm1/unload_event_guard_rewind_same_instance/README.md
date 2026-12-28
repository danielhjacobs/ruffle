This fixture exercises the AVM1 rewind reactivation path and checks
that reactivation preserves the same MovieClip instance.

The frame-1 child is placed at SWF depth 16385 (AVM1 depth 1) and receives
a dynamic marker. Its `onUnload` handler makes the frame-2
`RemoveObject2` use delayed removal. Frame 2 then has a `DoAction` tag
immediately after `RemoveObject2`, so the script runs in the same frame
before delayed unload actions are drained.

That frame-2 action creates a placeholder at the child's original positive
AVM1 depth and calls `swapDepths` on the retained original child, moving
the exact pending instance back to the original timeline slot. It installs
an `onLoad` handler and rewinds to frame 1.

A passing Flash trace must show that `onLoad` runs on the retained object,
that the current timeline child is strictly equal to the reference saved
in `_global`, and that the dynamic marker survives. A recreated clip with
the same symbol, name, or depth cannot satisfy these checks.
