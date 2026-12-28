This fixture starts on frame 1, advances to frame 3 (which places a new
instance after frame 2 removed the original), and then rewinds to frame 1.

The frame-3 MovieClip is retained in `_global` and stamped with a dynamic
property before the rewind. The test requires both object-reference equality
and the dynamic property to survive. This distinguishes actual MovieClip
reuse from constructing another instance with the same character ID, name,
and depth.

The rewind crosses frame 2's `RemoveObject2` and ends on frame 1, whose
`PlaceObject2` places the same character at the same depth. Only after the
rewind has reactivated the retained instance does the test install
`MovieClip.prototype.onUnload` and remove the clip again. A single callback
on this second removal confirms that the unload-event guard was reset for the
same MovieClip instance.
