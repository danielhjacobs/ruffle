if (_global.unloadGuardSameInstancePhase == undefined) {
    _global.unloadGuardSameInstancePhase = 0;
    _global.unloadGuardSameInstanceUnloadCalls = 0;
    _global.unloadGuardSameInstanceLoadCalls = 0;
    _global.unloadGuardSameInstanceMarker = "retained-pending-instance";
    _global.unloadGuardSameInstanceTarget = undefined;
    _global.unloadGuardSameInstanceDepth = undefined;
    _global.unloadGuardSameInstancePreserved = false;
    _global.unloadGuardSameInstanceMarkerPreserved = false;
    _global.unloadGuardSameInstanceTicks = 0;

    stop();

    var originalTarget = this["target"];
    originalTarget.fixtureMarker = _global.unloadGuardSameInstanceMarker;
    _global.unloadGuardSameInstanceTarget = originalTarget;
    _global.unloadGuardSameInstanceDepth = originalTarget.getDepth();
    trace("original target depth=" + _global.unloadGuardSameInstanceDepth);

    MovieClip.prototype.onLoad = function() {
        if (this._name == "target"
            && _global.unloadGuardSameInstanceUnloadCalls >= 1) {
            _global.unloadGuardSameInstanceLoadCalls++;
            trace("target onLoad "
                + _global.unloadGuardSameInstanceLoadCalls
                + " same="
                + (this == _global.unloadGuardSameInstanceTarget)
                + " marker=" + this.fixtureMarker
                + " depth=" + this.getDepth());
        }
    };

    MovieClip.prototype.onUnload = function() {
        if (this._name == "target") {
            _global.unloadGuardSameInstanceUnloadCalls++;
            trace("target onUnload "
                + _global.unloadGuardSameInstanceUnloadCalls
                + " marker=" + this.fixtureMarker
                + " depth=" + this.getDepth());

            if (_global.unloadGuardSameInstanceUnloadCalls == 1) {
                var parentClip = this._parent;

                // A pending-removal child is at a negative timeline depth.
                // Put a temporary sibling at its former depth and swap with
                // that object, preserving this exact MovieClip instance.
                var placeholder = parentClip.createEmptyMovieClip(
                    "depthRestorer",
                    _global.unloadGuardSameInstanceDepth
                );
                trace("placeholder depth before swap=" + placeholder.getDepth());
                this.swapDepths(placeholder);
                trace("target depth after swap=" + this.getDepth());
                trace("placeholder depth after swap=" + placeholder.getDepth());

                parentClip.gotoAndStop(1);

                var restored = parentClip["target"];
                _global.unloadGuardSameInstancePreserved =
                    restored == _global.unloadGuardSameInstanceTarget;
                _global.unloadGuardSameInstanceMarkerPreserved =
                    restored != undefined
                    && restored.fixtureMarker
                        == _global.unloadGuardSameInstanceMarker;

                trace("same MovieClip after reactivation="
                    + _global.unloadGuardSameInstancePreserved);
                trace("marker after reactivation="
                    + (restored == undefined ? "missing" : restored.fixtureMarker));

                parentClip.gotoAndStop(2);
            }
        }
    };

    this.onEnterFrame = function() {
        if (_global.unloadGuardSameInstancePhase == 0) {
            _global.unloadGuardSameInstancePhase = 1;
            trace("UNLOAD_GUARD_REACTIVATION_SAME_INSTANCE_START");
            this.gotoAndStop(2);
        } else {
            _global.unloadGuardSameInstanceTicks++;

            if (_global.unloadGuardSameInstanceTicks >= 8) {
                var targetRemoved = this["target"] == undefined;
                trace("load callbacks=" + _global.unloadGuardSameInstanceLoadCalls);
                trace("unload callbacks="
                    + _global.unloadGuardSameInstanceUnloadCalls);
                trace("target removed after delayed cleanup=" + targetRemoved);

                if (_global.unloadGuardSameInstancePreserved
                    && _global.unloadGuardSameInstanceMarkerPreserved
                    && _global.unloadGuardSameInstanceLoadCalls == 1
                    && _global.unloadGuardSameInstanceUnloadCalls == 2
                    && targetRemoved) {
                    trace("UNLOAD_EVENT_GUARD_SAME_INSTANCE_COMPLETE");
                } else {
                    trace("UNLOAD_EVENT_GUARD_SAME_INSTANCE_FAILED");
                }

                delete this.onEnterFrame;
            }
        }
    };
}
