This is a separate unload-event-guard control test. It unloads a child with
no onUnload handler installed, waits for explicit unloadMovie() to finish,
rewinds the parent, installs onUnload, and unloads the same path again.

The second onUnload callback is delivered in both Flash Player 32 and Ruffle
on the PR base and on the PR head. This covers the explicit unloadMovie
completion path, where finish_avm1_unload resets the guard. It does not by
itself exercise the separate pending-removal reactivation branch discussed
in P2; that finding should not be considered confirmed by this fixture.
