trace("UNLOAD_EVENT_GUARD_REWIND_PREIMPLEMENTATION_START");

if (_global.unloadRewindPhase == undefined) {
    _global.unloadRewindPhase = 0;
    _global.unloadRewindUnloadCalls = 0;
    _global.unloadRewindTicks = 0;
    _global.unloadRewindOriginalMarker = "same-script-state";
    target.marker = _global.unloadRewindOriginalMarker;
}

// The first removal occurs before a method-style onUnload handler exists.
// Install the handler only after the parent timeline has restored the child.
if (_global.unloadRewindPhase >= 2) {
    MovieClip.prototype.onUnload = function() {
        if (this._name == "target") {
            _global.unloadRewindUnloadCalls++;
            trace("target onUnload " + _global.unloadRewindUnloadCalls
                + " marker=" + this.marker);
        }
    };
}

this.onEnterFrame = function() {
    _global.unloadRewindTicks++;

    if (_global.unloadRewindPhase == 0) {
        _global.unloadRewindPhase = 1;
        trace("remove target by advancing to frame 2");
        this.gotoAndStop(2);
    } else if (_global.unloadRewindPhase == 1 && target == undefined) {
        _global.unloadRewindPhase = 2;
        trace("target removed; rewind parent to frame 1");
        this.gotoAndStop(1);
    } else if (_global.unloadRewindPhase == 2 && target != undefined) {
        trace("target restored marker=" + target.marker);
        trace("same marker after rewind: "
            + (target.marker == _global.unloadRewindOriginalMarker));
        _global.unloadRewindPhase = 3;
        this.gotoAndStop(2);
    } else if (_global.unloadRewindPhase == 3 && target == undefined) {
        _global.unloadRewindPhase = 4;
        trace("second timeline removal completed; unloadCalls="
            + _global.unloadRewindUnloadCalls);

        if (_global.unloadRewindUnloadCalls == 1
            && target == undefined) {
            trace("UNLOAD_EVENT_GUARD_COMPLETE");
        } else {
            trace("UNLOAD_EVENT_GUARD_UNEXPECTED");
        }
        delete this.onEnterFrame;
    } else if (_global.unloadRewindTicks == 15) {
        trace("UNLOAD_EVENT_GUARD_TIMEOUT phase=" + _global.unloadRewindPhase
            + " frame=" + this._currentframe
            + " target=" + (target != undefined)
            + " unloadCalls=" + _global.unloadRewindUnloadCalls);
        delete this.onEnterFrame;
    }
};
