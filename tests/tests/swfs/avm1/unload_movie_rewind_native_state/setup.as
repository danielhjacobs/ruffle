trace("UNLOAD_MOVIE_REWIND_NATIVE_STATE_START");

if (_global.unloadNativeStatePhase == undefined) {
    _global.unloadNativeStatePhase = 0;
    _global.unloadNativeStateTicks = 0;
    _global.unloadNativeStateOriginal = target;

    target._x = 137;
    target._y = 91;

    trace("original target depth=" + target.getDepth());
    trace("original target transform=" + target._x + "," + target._y);

    this.onEnterFrame = function() {
        _global.unloadNativeStateTicks++;

        if (_global.unloadNativeStatePhase == 0
            && this._currentframe == 2) {
            _global.unloadNativeStatePhase = 1;
            trace("first unloadMovie");
            target.unloadMovie();
        } else if (_global.unloadNativeStatePhase == 1
            && target._totalframes == 0) {
            _global.unloadNativeStatePhase = 2;
            trace("native transform immediately after unload="
                + target._x + "," + target._y);
            trace("unload completed; rewind parent timeline");

            this.gotoAndStop(1);

            var restored = this["target"];
            var samePathReference =
                restored == _global.unloadNativeStateOriginal;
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
                trace("UNLOAD_MOVIE_REWIND_NATIVE_STATE_COMPLETE");
            } else {
                trace("UNLOAD_MOVIE_REWIND_NATIVE_STATE_FAILED");
            }

            delete this.onEnterFrame;
        } else if (_global.unloadNativeStateTicks >= 18
            && _global.unloadNativeStatePhase != 2) {
            trace("UNLOAD_MOVIE_REWIND_NATIVE_STATE_TIMEOUT"
                + " phase=" + _global.unloadNativeStatePhase
                + " frame=" + this._currentframe
                + " target totalframes=" + target._totalframes);
            delete this.onEnterFrame;
        }
    };
}
