This fixture verifies that a MovieClip's native display-object instance is
reused when its parent timeline rewinds across a placement at the same depth.

The test stores a MovieClip reference, assigns distinctive native transform
values (`_x = 137`, `_y = 91`), and calls `unloadMovie()` on the child.
After the unload completes, it rewinds the parent to the frame that places
the child. The unloaded child is expected to remain the same native
MovieClip: its internal timeline remains empty (`_totalframes == 0`) and its
native transform remains `137,91`.

AVM1 MovieClip equality is path-based, so equality alone is not proof of native
identity; the empty timeline and transform state are additional observations.

The rewind must also preserve the original native transform when its placement tag omits a matrix.
The matrix-presence bit is retained so an omitted PlaceObject matrix does not become an explicit identity transform during rewind.

The matrix-presence bit is retained so an omitted PlaceObject matrix does not become an explicit identity transform during rewind.
