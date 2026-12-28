trace("UNLOAD_EVENT_GUARD_START");

if (_global.unloadGuardPhase == undefined) {
    _global.unloadGuardPhase = 0;
    _global.unloadGuardCalls = 0;
    _global.unloadGuardTicks = 0;
}

if (_global.unloadGuardPhase >= 2) {
    MovieClip.prototype.onUnload = function() {
        if (this._name == "target") {
            _global.unloadGuardCalls++;
            trace("target onUnload " + _global.unloadGuardCalls);
        }
    };
}

this.onEnterFrame = function() {
    _global.unloadGuardTicks++;

    if (_global.unloadGuardPhase == 0 && this._currentframe == 2) {
        _global.unloadGuardPhase = 1;
        trace("first unloadMovie (no onUnload handler installed)");
        target.unloadMovie();
    } else if (_global.unloadGuardPhase == 1 && target._totalframes == 0) {
        _global.unloadGuardPhase = 2;
        trace("first unload completed; rewinding");
        this.gotoAndStop(1);
    } else if (_global.unloadGuardPhase == 2 && this._currentframe == 1) {
        _global.unloadGuardPhase = 3;
        trace("after rewind; target totalframes=" + target._totalframes);
        target.unloadMovie();
    } else if (_global.unloadGuardPhase == 3 && _global.unloadGuardCalls >= 1) {
        _global.unloadGuardPhase = 4;
        trace("UNLOAD_EVENT_GUARD_COMPLETE");
        delete this.onEnterFrame;
    } else if (_global.unloadGuardTicks == 15) {
        trace("UNLOAD_EVENT_GUARD_FAILED unloadCalls=" + _global.unloadGuardCalls
            + " phase=" + _global.unloadGuardPhase
            + " frame=" + this._currentframe
            + " target totalframes=" + target._totalframes);
        delete this.onEnterFrame;
    }
};
