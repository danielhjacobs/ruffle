This diagnostic fixture is based on the pre-implementation base of PR #25656.

The timeline-placed target is unloaded from frame 2, then the root timeline rewinds
to frame 1 and attempts a second unload. State and callback counters live in
_global because frame 1's DoAction executes again during the rewind.
