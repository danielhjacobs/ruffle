This regression preserves an unloaded child MovieClip across a rewind of its
parent timeline. It keeps a reference to the original child and sets native
display-object transform state before calling unloadMovie().

The assertions distinguish the unloaded, empty child timeline from a fresh
timeline instance and check that its native transform survives the parent
rewind. MovieClip equality in AVM1 is path-based, so the equality assertion is
only supplementary; the empty timeline and preserved native transform are the
observable state checks.
