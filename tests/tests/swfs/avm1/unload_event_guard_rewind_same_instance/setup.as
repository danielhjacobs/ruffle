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

    // These handlers make the first removal delayed. The onUnload callback
    // restores the pending clip to its original timeline depth before
    // rewinding, so the rewind's final PlaceObject finds this exact instance.
    MovieClip.prototype.onLoad = function() {
        if (this._name == "target") {
            _global.unloadGuardSameInstanceLoadCalls++;
            trace("target onLoad "
                + _global.unloadGuardSameInstanceLoadCalls
                + " same="
                + (this == _global.unloadGuardSameInstanceTarget)
                + " marker=" + this.fixtureMarker);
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

                // queue_removal moves this pending clip to a negative depth.
                // Put it back at the timeline depth without clearing its
                // pending-removal flag, then rewind to frame 1.
                this.swapDepths(_global.unloadGuardSameInstanceDepth);
                trace("restored pending depth=" + this.getDepth());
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

                // Remove the reactivated instance again before the first
                // delayed-removal ClearAvm1UnloadEvent action can run. This
                // checks that reactivation itself reset the unload-event guard.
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

            // Delayed removal and its event actions run after the synchronous
            // goto/onUnload/onLoad sequence above.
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
