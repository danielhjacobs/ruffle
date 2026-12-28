if (_global.p2PersistentFrameInitialized != true) {
    _global.p2PersistentFrameInitialized = true;
    _global.p2PersistentFrameUnloads = 0;
    _global.p2PersistentFrameLoads = 0;
    _global.p2PersistentFrameConstructs = 0;
    _global.p2PersistentFrameTicks = 0;

    var target = this["target"];
    target.fixtureMarker = "original-persistent-instance";
    var sentinel = target.createEmptyMovieClip("nativeSentinel", 7);
    sentinel.fixtureMarker = "original-nested-child";

    trace("frame 1 initialized target depth=" + target.getDepth());

    MovieClip.prototype.onConstruct = function() {
        if (this._name == "target") {
            _global.p2PersistentFrameConstructs =
                _global.p2PersistentFrameConstructs + 1;
            trace("target onConstruct "
                + _global.p2PersistentFrameConstructs
                + " marker=" + this.fixtureMarker
                + " depth=" + this.getDepth());
        }
    };

    MovieClip.prototype.onLoad = function() {
        if (this._name == "target") {
            _global.p2PersistentFrameLoads =
                _global.p2PersistentFrameLoads + 1;
            trace("target onLoad "
                + _global.p2PersistentFrameLoads
                + " marker=" + this.fixtureMarker
                + " depth=" + this.getDepth());
        }
    };

    MovieClip.prototype.onUnload = function() {
        if (this._name == "target") {
            _global.p2PersistentFrameUnloads =
                _global.p2PersistentFrameUnloads + 1;
            trace("target onUnload "
                + _global.p2PersistentFrameUnloads
                + " marker=" + this.fixtureMarker
                + " child="
                + (this.nativeSentinel == undefined
                    ? "missing"
                    : this.nativeSentinel.fixtureMarker)
                + " depth=" + this.getDepth()
                + " parentFrame=" + this._parent._currentframe);

            if (_global.p2PersistentFrameUnloads == 1) {
                this._parent.gotoAndStop(2);
                var restored = this._parent["target"];
                trace("rewind returned parentFrame=" + this._parent._currentframe);
                trace("restored target present=" + (restored != undefined));
                trace("restored target depth="
                    + (restored == undefined ? "missing" : restored.getDepth()));
                trace("original this depth after rewind=" + this.getDepth());
                trace("restored target marker="
                    + (restored == undefined ? "missing" : restored.fixtureMarker));
                trace("restored child marker="
                    + (restored == undefined || restored.nativeSentinel == undefined
                        ? "missing"
                        : restored.nativeSentinel.fixtureMarker));
                trace("load callbacks during rewind=" + _global.p2PersistentFrameLoads);
                trace("construct callbacks during rewind=" + _global.p2PersistentFrameConstructs);
                trace("old reference equals restored="
                    + (this == restored));
            }
        }
    };

    this.onEnterFrame = function() {
        _global.p2PersistentFrameTicks =
            _global.p2PersistentFrameTicks + 1;

        if (_global.p2PersistentFrameTicks == 1) {
            this.gotoAndStop(2);
            trace("advanced to persistent frame 2");
        } else if (_global.p2PersistentFrameTicks == 3) {
            this.gotoAndStop(3);
            trace("requested frame 3 removal");
        } else if (_global.p2PersistentFrameTicks == 7) {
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
            trace("final load callbacks=" + _global.p2PersistentFrameLoads);
            trace("final construct callbacks=" + _global.p2PersistentFrameConstructs);
            trace("unload callbacks=" + _global.p2PersistentFrameUnloads);
            trace("P2_PERSISTENT_FRAME_REACTIVATION_PROBE_COMPLETE");
            delete this.onEnterFrame;
        }
    };
}
