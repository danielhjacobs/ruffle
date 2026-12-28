This fixture checks that a child MovieClip retains its native display-object
instance and transform when its parent timeline rewinds after unloadMovie().

The test saves a reference, sets _x=137 and _y=91, unloads the child, waits for
the unloaded timeline to be published, and rewinds the parent. Flash Player
retains the empty child timeline (_totalframes == 0) and the native transform
(137,91). AVM1 MovieClip equality is path-based, so the equality assertion is
supplementary; the unloaded timeline and native transform are the observable
state checks.

The mismatch exists on the PR base as well as on the original PR head. This
test is marked as a known Ruffle failure in the test-only first commit. The
final implementation commit fixes the rewind matrix handling and removes
both the known_failure marker and the Ruffle-specific output baseline.
