if (_global.p2OnUnloadRewindInitialized != true) {
    _global.p2OnUnloadRewindInitialized = true;
    _global.p2OnUnloadRewindConstructs = 0;
    _global.p2OnUnloadRewindLoads = 0;
    _global.p2OnUnloadRewindUnloads = 0;
    _global.p2OnUnloadRewindTicks = 0;
    _global.p2OnUnloadRewindPhase = 0;
    _global.p2OnUnloadRewindPreserved = false;

    MovieClip.prototype.onConstruct = function() {
        if (this._name == "target") {
            _global.p2OnUnloadRewindConstructs =
                _global.p2OnUnloadRewindConstructs + 1;
            trace("target onConstruct "
                + _global.p2OnUnloadRewindConstructs
                + " marker=" + this.fixtureMarker);
        }
    };

    MovieClip.prototype.onLoad = function() {
        if (this._name == "target") {
            _global.p2OnUnloadRewindLoads =
                _global.p2OnUnloadRewindLoads + 1;
            trace("target onLoad "
                + _global.p2OnUnloadRewindLoads
                + " marker=" + this.fixtureMarker
                + " depth=" + this.getDepth());
        }
    };

    MovieClip.prototype.onUnload = function() {
        if (this._name == "target") {
            _global.p2OnUnloadRewindUnloads =
                _global.p2OnUnloadRewindUnloads + 1;
            trace("target onUnload "
                + _global.p2OnUnloadRewindUnloads
                + " marker=" + this.fixtureMarker
                + " depth=" + this.getDepth()
                + " parentFrame=" + this._parent._currentframe);

            // Rewind while Flash is still dispatching onUnload, before it
            // attaches actions belonging to the frame that removed this clip.
            if (_global.p2OnUnloadRewindUnloads == 1) {
                trace("rewind from onUnload: begin");
                this._parent.gotoAndStop(2);
                trace("rewind from onUnload: returned parentFrame="
                    + this._parent._currentframe);
            }
        }
    };

    this.onEnterFrame = function() {
        _global.p2OnUnloadRewindTicks =
            _global.p2OnUnloadRewindTicks + 1;

        if (_global.p2OnUnloadRewindPhase == 0) {
            _global.p2OnUnloadRewindPhase = 1;
            trace("P2_ONUNLOAD_REWIND_PROBE_START");
            this.gotoAndStop(2);
            trace("initial navigation returned frame=" + this._currentframe);
        } else if (_global.p2OnUnloadRewindPhase == 1
            && _global.p2OnUnloadRewindTicks >= 3) {
            _global.p2OnUnloadRewindPhase = 2;
            trace("requesting first timeline removal");
            this.gotoAndStop(3);
            trace("first removal navigation returned frame="
                + this._currentframe);
        } else if (_global.p2OnUnloadRewindPhase == 2
            && _global.p2OnUnloadRewindTicks >= 6) {
            var target = this["target"];
            var markerPreserved = target != undefined
                && target.fixtureMarker == "original-target-state";
            var childPreserved = target != undefined
                && target.nativeSentinel != undefined
                && target.nativeSentinel.fixtureMarker == "original-child-state";

            trace("after onUnload rewind parentFrame=" + this._currentframe);
            trace("target present=" + (target != undefined));
            trace("target marker="
                + (target == undefined ? "missing" : target.fixtureMarker));
            trace("nested marker="
                + (target == undefined || target.nativeSentinel == undefined
                    ? "missing"
                    : target.nativeSentinel.fixtureMarker));
            trace("construct callbacks=" + _global.p2OnUnloadRewindConstructs);
            trace("load callbacks=" + _global.p2OnUnloadRewindLoads);
            trace("unload callbacks=" + _global.p2OnUnloadRewindUnloads);

            _global.p2OnUnloadRewindPreserved =
                markerPreserved && childPreserved
                && _global.p2OnUnloadRewindConstructs == 1;
            trace("same native timeline instance preserved="
                + _global.p2OnUnloadRewindPreserved);

            _global.p2OnUnloadRewindPhase = 3;
            if (_global.p2OnUnloadRewindPreserved) {
                // Remove the restored instance a second time. A genuine
                // reactivation should permit another onUnload on this instance.
                this.gotoAndStop(3);
                trace("second removal navigation returned frame="
                    + this._currentframe);
            }
        } else if (_global.p2OnUnloadRewindPhase == 3
            && _global.p2OnUnloadRewindTicks >= 9) {
            trace("final parentFrame=" + this._currentframe);
            trace("final construct callbacks=" + _global.p2OnUnloadRewindConstructs);
            trace("final load callbacks=" + _global.p2OnUnloadRewindLoads);
            trace("final unload callbacks=" + _global.p2OnUnloadRewindUnloads);

            if (_global.p2OnUnloadRewindPreserved
                && _global.p2OnUnloadRewindUnloads >= 2) {
                trace("P2_ONUNLOAD_REWIND_SAME_INSTANCE_CONFIRMED");
            } else {
                trace("P2_ONUNLOAD_REWIND_SAME_INSTANCE_NOT_CONFIRMED");
            }
            trace("P2_ONUNLOAD_REWIND_PROBE_COMPLETE");
            delete this.onEnterFrame;
        }
    };
}
