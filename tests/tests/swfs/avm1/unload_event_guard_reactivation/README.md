This fixture probes the AVM1 rewind reactivation path relevant to the
unload-event guard finding.

It installs an onUnload handler so removeMovieClip uses delayed removal,
then attempts to swap the pending MovieClip back to its original positive
depth. The parent timeline rewinds, and the test checks that the saved
instance marker is retained. It then replaces onUnload and removes the
reactivated instance again before the delayed-removal queue is expected to
drain. Flash Player must demonstrate both callbacks for this to be a valid
P2 regression fixture.
