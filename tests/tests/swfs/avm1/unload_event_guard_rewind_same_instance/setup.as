trace("UNLOAD_EVENT_GUARD_SAME_INSTANCE_START");

if (_global.unloadGuardSameInstancePhase == undefined) {
    _global.unloadGuardSameInstancePhase = 0;
    _global.unloadGuardSameInstanceTicks = 0;
    _global.unloadGuardSameInstanceOriginal = target;

    // These are native display-object transforms, not properties stored only
    // on the AVM1 script object. unloadMovie replaces the script state, but a
    // retained native MovieClip should keep its transform across the parent's
    // timeline rewind. A newly constructed symbol instance starts at 0,0.
    target._x = 137;
    target._y = 91;

    trace("original target depth=" + target.getDepth());
    trace("original target transform=" + target._x + "," + target._y);

    this.onEnterFrame = function() {
        _global.unloadGuardSameInstanceTicks++;

        if (_global.unloadGuardSameInstancePhase == 0
            && this._currentframe == 2) {
            _global.unloadGuardSameInstancePhase = 1;
            trace("first unloadMovie");
            target.unloadMovie();
        } else if (_global.unloadGuardSameInstancePhase == 1
            && target._totalframes == 0) {
            _global.unloadGuardSameInstancePhase = 2;
            trace("native transform immediately after unload="
                + target._x + "," + target._y);
            trace("unload completed; rewind parent timeline");

            this.gotoAndStop(1);

            var restored = this["target"];
            var samePathReference =
                restored == _global.unloadGuardSameInstanceOriginal;
            var emptyTimelinePreserved = restored._totalframes == 0;
            var xPreserved = restored._x == 137;
            var yPreserved = restored._y == 91;

            trace("target totalframes after rewind=" + restored._totalframes);
            trace("retained MovieClip reference equality=" + samePathReference);
            trace("native transform after rewind=" + restored._x + "," + restored._y);

            // Reference equality alone is insufficient here because AVM1
            // MovieClip references compare their paths. The unloaded timeline
            // and native transform together distinguish the same display
            // object from a newly constructed clip at the same depth.
            if (samePathReference
                && emptyTimelinePreserved
                && xPreserved
                && yPreserved) {
                trace("UNLOAD_EVENT_GUARD_SAME_INSTANCE_COMPLETE");
            } else {
                trace("UNLOAD_EVENT_GUARD_SAME_INSTANCE_FAILED");
            }

            delete this.onEnterFrame;
        } else if (_global.unloadGuardSameInstanceTicks >= 18
            && _global.unloadGuardSameInstancePhase != 2) {
            trace("UNLOAD_EVENT_GUARD_SAME_INSTANCE_TIMEOUT"
                + " phase=" + _global.unloadGuardSameInstancePhase
                + " frame=" + this._currentframe
                + " target totalframes=" + target._totalframes);
            delete this.onEnterFrame;
        }
    };
}
