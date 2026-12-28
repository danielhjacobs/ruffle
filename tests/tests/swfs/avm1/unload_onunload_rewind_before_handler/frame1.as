if (_global.p2PreCallbackRewindInitialized != true) {
    _global.p2PreCallbackRewindInitialized = true;
    _global.p2PreCallbackRewindUnloads = 0;
    _global.p2PreCallbackRewindLoads = 0;
    _global.p2PreCallbackRewindConstructs = 0;
    _global.p2PreCallbackRewindTicks = 0;

    var target = this["target"];
    target.fixtureMarker = "original-precallback-instance";
    var sentinel = target.createEmptyMovieClip("nativeSentinel", 7);
    sentinel.fixtureMarker = "original-precallback-child";

    trace("frame 1 initialized target depth=" + target.getDepth());

    MovieClip.prototype.onConstruct = function() {
        if (this._name == "target") {
            _global.p2PreCallbackRewindConstructs =
                _global.p2PreCallbackRewindConstructs + 1;
            trace("target onConstruct "
                + _global.p2PreCallbackRewindConstructs
                + " marker=" + this.fixtureMarker
                + " depth=" + this.getDepth());
        }
    };

    MovieClip.prototype.onLoad = function() {
        if (this._name == "target") {
            _global.p2PreCallbackRewindLoads =
                _global.p2PreCallbackRewindLoads + 1;
            trace("target onLoad "
                + _global.p2PreCallbackRewindLoads
                + " marker=" + this.fixtureMarker
                + " depth=" + this.getDepth());
        }
    };

    MovieClip.prototype.onUnload = function() {
        if (this._name == "target") {
            _global.p2PreCallbackRewindUnloads =
                _global.p2PreCallbackRewindUnloads + 1;
            trace("target onUnload "
                + _global.p2PreCallbackRewindUnloads
                + " marker=" + this.fixtureMarker
                + " child="
                + (this.nativeSentinel == undefined
                    ? "missing"
                    : this.nativeSentinel.fixtureMarker)
                + " depth=" + this.getDepth()
                + " parentFrame=" + this._parent._currentframe);
        }
    };

    this.onEnterFrame = function() {
        _global.p2PreCallbackRewindTicks =
            _global.p2PreCallbackRewindTicks + 1;

        if (_global.p2PreCallbackRewindTicks == 1) {
            this.gotoAndStop(2);
            trace("advanced to persistent frame 2");
        } else if (_global.p2PreCallbackRewindTicks == 3) {
            this.gotoAndStop(3);
            trace("requested frame 3 removal");
        } else if (_global.p2PreCallbackRewindTicks == 8) {
            var current = this["target"];
            trace("final parentFrame=" + this._currentframe);
            trace("final target present=" + (current != undefined));
            trace("final target depth="
                + (current == undefined ? "missing" : current.getDepth()));
            trace("final target marker="
                + (current == undefined ? "missing" : current.fixtureMarker));
            trace("final child marker="
                + (current == undefined || current.nativeSentinel == undefined
                    ? "missing"
                    : current.nativeSentinel.fixtureMarker));
            trace("final onLoad callbacks=" + _global.p2PreCallbackRewindLoads);
            trace("final onConstruct callbacks=" + _global.p2PreCallbackRewindConstructs);
            trace("final onUnload callbacks=" + _global.p2PreCallbackRewindUnloads);
            trace("P2_PRE_CALLBACK_REWIND_PROBE_COMPLETE");
            delete this.onEnterFrame;
        }
    };
}
