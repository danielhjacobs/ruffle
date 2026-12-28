This fixture verifies that a MovieClip's native display-object instance is
reused when its parent timeline rewinds across a placement at the same depth.

The test stores a MovieClip reference, assigns distinctive native transform
values (`_x = 137`, `_y = 91`), and calls `unloadMovie()` on the child.
After the unload completes, it rewinds the parent to the frame that places
the child. The unloaded child is expected to remain the same native
MovieClip: its internal timeline remains empty (`_totalframes == 0`) and its
native transform remains `137,91`.

The reference-equality check is included as a secondary observation only:
AVM1 `MovieClip` values compare by path, so equality alone does not prove
native object identity. The empty timeline and preserved native transform
distinguish the reused unloaded clip from a newly constructed symbol
instance at the same timeline depth.

This fixture proves native-instance preservation through timeline rewind. It
does not test the separate unload-event-guard reset path: `finish_avm1_unload`
resets that guard as part of the explicit `unloadMovie()` operation.
