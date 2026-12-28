if (_global.p2NestedChildRewindInitialized != true) {
    _global.p2NestedChildRewindInitialized = true;
    _global.p2NestedChildRewindUnloads = 0;
    _global.p2NestedChildRewindChildUnloads = 0;
    _global.p2NestedChildRewindLoads = 0;
    _global.p2NestedChildRewindTicks = 0;
    _global.p2NestedChildRewindRoot = this;

    var target = this["target"];
    target.fixtureMarker = "original-parent-instance";

    var sentinel = target.createEmptyMovieClip("nativeSentinel", 7);
    sentinel.fixtureMarker = "original-nested-child";
    sentinel.onUnload = function() {
        _global.p2NestedChildRewindChildUnloads =
            _global.p2NestedChildRewindChildUnloads + 1;
        trace("nested child onUnload "
            + _global.p2NestedChildRewindChildUnloads
            + " marker=" + this.fixtureMarker
            + " depth=" + this.getDepth()
            + " parentDepth=" + this._parent.getDepth());

        if (_global.p2NestedChildRewindChildUnloads == 1) {
            trace("nested child rewinds root: begin");
            _global.p2NestedChildRewindRoot.gotoAndStop(2);
            var restored = _global.p2NestedChildRewindRoot["target"];
            trace("nested child rewind returned rootFrame="
                + _global.p2NestedChildRewindRoot._currentframe);
            trace("restored parent present=" + (restored != undefined));
            trace("restored parent depth="
                + (restored == undefined ? "missing" : restored.getDepth()));
            trace("restored parent marker="
                + (restored == undefined ? "missing" : restored.fixtureMarker));
            trace("restored child marker="
                + (restored == undefined || restored.nativeSentinel == undefined
                    ? "missing"
                    : restored.nativeSentinel.fixtureMarker));
        }
    };

    MovieClip.prototype.onLoad = function() {
        if (this._name == "target") {
            _global.p2NestedChildRewindLoads =
                _global.p2NestedChildRewindLoads + 1;
            trace("parent onLoad "
                + _global.p2NestedChildRewindLoads
                + " marker=" + this.fixtureMarker
                + " depth=" + this.getDepth());
        }
    };

    MovieClip.prototype.onUnload = function() {
        if (this._name == "target") {
            _global.p2NestedChildRewindUnloads =
                _global.p2NestedChildRewindUnloads + 1;
            trace("parent onUnload "
                + _global.p2NestedChildRewindUnloads
                + " marker=" + this.fixtureMarker
                + " child="
                + (this.nativeSentinel == undefined
                    ? "missing"
                    : this.nativeSentinel.fixtureMarker)
                + " depth=" + this.getDepth()
                + " rootFrame=" + _global.p2NestedChildRewindRoot._currentframe);
        }
    };

    this.onEnterFrame = function() {
        _global.p2NestedChildRewindTicks =
            _global.p2NestedChildRewindTicks + 1;

        if (_global.p2NestedChildRewindTicks == 1) {
            this.gotoAndStop(2);
            trace("advanced root to persistent frame 2");
        } else if (_global.p2NestedChildRewindTicks == 3) {
            this.gotoAndStop(3);
            trace("requested frame 3 removal");
        } else if (_global.p2NestedChildRewindTicks == 8) {
            var current = this["target"];
            trace("final rootFrame=" + this._currentframe);
            trace("final target present=" + (current != undefined));
            trace("final target depth="
                + (current == undefined ? "missing" : current.getDepth()));
            trace("final parent marker="
                + (current == undefined ? "missing" : current.fixtureMarker));
            trace("final child marker="
                + (current == undefined || current.nativeSentinel == undefined
                    ? "missing"
                    : current.nativeSentinel.fixtureMarker));
            trace("nested child unload callbacks="
                + _global.p2NestedChildRewindChildUnloads);
            trace("parent unload callbacks=" + _global.p2NestedChildRewindUnloads);
            trace("parent load callbacks=" + _global.p2NestedChildRewindLoads);
            trace("P2_NESTED_CHILD_REWIND_PROBE_COMPLETE");
            delete this.onEnterFrame;
        }
    };
}
