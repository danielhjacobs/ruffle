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

    // An onUnload handler makes RemoveObject2 use delayed removal. This keeps
    // the pending child in the parent's depth list until the unload actions
    // are processed after the current frame's DoAction tags.
    MovieClip.prototype.onUnload = function() {
        if (this._name == "target") {
            _global.unloadGuardSameInstanceUnloadCalls++;
            trace("target onUnload "
                + _global.unloadGuardSameInstanceUnloadCalls
                + " same="
                + (this == _global.unloadGuardSameInstanceTarget)
                + " marker=" + this.fixtureMarker
                + " depth=" + this.getDepth());
        }
    };

    this.onEnterFrame = function() {
        if (_global.unloadGuardSameInstancePhase == 0) {
            _global.unloadGuardSameInstancePhase = 1;
            trace("UNLOAD_GUARD_REACTIVATION_SAME_INSTANCE_START");
            this.gotoAndStop(2);
        } else {
            _global.unloadGuardSameInstanceTicks++;

            if (_global.unloadGuardSameInstanceTicks >= 6) {
                var target = this["target"];
                var sameReference =
                    target == _global.unloadGuardSameInstanceTarget;
                var markerPreserved = target != undefined
                    && target.fixtureMarker
                        == _global.unloadGuardSameInstanceMarker;

                trace("same MovieClip reference at final timeline depth="
                    + sameReference);
                trace("dynamic marker at final timeline depth="
                    + (target == undefined ? "missing" : target.fixtureMarker));
                trace("load callbacks=" + _global.unloadGuardSameInstanceLoadCalls);
                trace("unload callbacks="
                    + _global.unloadGuardSameInstanceUnloadCalls);

                if (_global.unloadGuardSameInstancePreserved
                    && _global.unloadGuardSameInstanceMarkerPreserved
                    && sameReference
                    && markerPreserved
                    && _global.unloadGuardSameInstanceLoadCalls == 1) {
                    trace("UNLOAD_EVENT_GUARD_SAME_INSTANCE_COMPLETE");
                } else {
                    trace("UNLOAD_EVENT_GUARD_SAME_INSTANCE_FAILED");
                }

                delete this.onEnterFrame;
            }
        }
    };
}
