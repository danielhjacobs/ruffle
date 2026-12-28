trace("UNLOAD_EVENT_GUARD_SAME_INSTANCE_START");

if (_global.unloadGuardSameInstancePhase == undefined) {
    _global.unloadGuardSameInstancePhase = 0;
    _global.unloadGuardSameInstanceTicks = 0;
    _global.unloadGuardSameInstanceOriginal = target;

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
