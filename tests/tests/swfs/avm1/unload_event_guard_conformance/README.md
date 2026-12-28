This fixture checks that unload-event suppression is scoped to an AVM1 script
state, rather than permanently to the underlying display object.

A timeline-placed target is unloaded from frame 2 before an onUnload handler is
installed. The root timeline then rewinds to frame 1, where the handler is
installed, and unloads the restored target a second time. The second unload
must invoke the new handler.
