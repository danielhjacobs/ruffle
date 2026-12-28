if (_global.p2ReactivationPhase == undefined) {
    _global.p2ReactivationPhase = 0;
    _global.p2ReactivationTicks = 0;
    _global.p2FirstUnloadCalls = 0;
    _global.p2SecondUnloadCalls = 0;
    _global.p2LoadCalls = 0;
    _global.p2Marker = "same-native-movieclip";
    _global.p2Original = target;

    target.fixtureMarker = _global.p2Marker;
    target.onLoad = function() {
        _global.p2LoadCalls++;
        trace("target onLoad " + _global.p2LoadCalls);
    };
    target.onUnload = function() {
        _global.p2FirstUnloadCalls++;
        trace("first onUnload " + _global.p2FirstUnloadCalls);

        if (_global.p2ReactivationPhase == 0) {
            _global.p2ReactivationPhase = 1;

            // The pending-removal target is still directly accessible as
            // this. Restore its positive depth from within the handler.
            trace("pending target depth=" + this.getDepth());
            this.swapDepths(1);
            trace("depth after this.swapDepths(1)=" + this.getDepth());

            var parent = this._parent;
            parent.gotoAndStop(1);

            var restored = parent["target"];
            _global.p2SameInstance =
                restored == _global.p2Original
                && restored.fixtureMarker == _global.p2Marker;
            trace("same MovieClip after rewind=" + _global.p2SameInstance);
            trace("restored depth=" + restored.getDepth());
            trace("restored marker=" + restored.fixtureMarker);

            restored.onUnload = function() {
                _global.p2SecondUnloadCalls++;
                trace("second onUnload " + _global.p2SecondUnloadCalls);
            };

            _global.p2ReactivationPhase = 2;
            restored.removeMovieClip();
            trace("second removeMovieClip returned");
        }
    };

    this.onEnterFrame = function() {
        _global.p2ReactivationTicks++;
        if (_global.p2ReactivationPhase == 2
            && _global.p2ReactivationTicks >= 6) {
            trace("same MovieClip=" + _global.p2SameInstance);
            trace("onLoad callbacks=" + _global.p2LoadCalls);
            trace("first onUnload callbacks=" + _global.p2FirstUnloadCalls);
            trace("second onUnload callbacks=" + _global.p2SecondUnloadCalls);

            if (_global.p2SameInstance
                && _global.p2LoadCalls >= 1
                && _global.p2FirstUnloadCalls == 1
                && _global.p2SecondUnloadCalls == 1) {
                trace("P2_UNLOAD_EVENT_REACTIVATION_COMPLETE");
            } else {
                trace("P2_UNLOAD_EVENT_REACTIVATION_FAILED");
            }
            delete this.onEnterFrame;
        }
    };
}
