This diagnostic fixture is based on the pre-implementation base of PR #25656.

The timeline-placed target is unloaded from frame 2 without an onUnload handler
installed. After the unloaded state is observed, the parent timeline rewinds to
frame 1, where MovieClip.prototype.onUnload is installed before the second
unload request. State and callback counters live in _global because frame 1's
DoAction executes again during the rewind.
