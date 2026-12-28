This fixture checks that a child MovieClip retains its native display-object
instance and transform when its parent timeline rewinds after unloadMovie().

The test saves a reference, sets _x=137 and _y=91, unloads the child, waits for
the unloaded timeline to be published, and rewinds the parent. Flash Player
retains the empty child timeline (_totalframes == 0) and the native transform
(137,91). AVM1 MovieClip equality is path-based, so the equality assertion is
supplementary; the unloaded timeline and native transform are the observable
state checks.

The mismatch was present on the PR base as well as on the original PR head.
The test-only first commit records the Flash expectation and the Ruffle
baseline. The final implementation commit preserves the native matrix when
rewind synthesizes a default for a PlaceObject tag that did not specify one,
then removes the known_failure marker and Ruffle baseline.
