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

    // This handler delays the first timeline removal, leaving the same clip
    // pending in the parent while the frame action continues.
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

            // Queue the delayed unload, but continue running this frame action
            // before the queued onUnload callback is dispatched.
            this.gotoAndStop(2);
            trace("target depth after RemoveObject2=" + originalTarget.getDepth());

            // Restore the pending clip using an object-to-object depth swap.
            // The high SWF depth maps to the positive AVM depth saved above.
            var placeholder = this.createEmptyMovieClip(
                "depthRestorer",
                _global.unloadGuardSameInstanceDepth
            );
            trace("placeholder depth before swap=" + placeholder.getDepth());
            originalTarget.swapDepths(placeholder);
            trace("target depth after swap=" + originalTarget.getDepth());
            trace("placeholder depth after swap=" + placeholder.getDepth());

            // Install onLoad only after the first frame's initial Load event,
            // then rewind. The pending-removal instance should be reused at
            // the original depth and dispatch this onLoad callback.
            MovieClip.prototype.onLoad = function() {
                if (this._name == "target"
                    && _global.unloadGuardSameInstanceLoadCalls == 0) {
                    _global.unloadGuardSameInstanceLoadCalls++;
                    var parentClip = this._parent;
                    var restored = parentClip["target"];

                    _global.unloadGuardSameInstancePreserved =
                        this == _global.unloadGuardSameInstanceTarget
                        && restored == _global.unloadGuardSameInstanceTarget;
                    _global.unloadGuardSameInstanceMarkerPreserved =
                        this.fixtureMarker
                            == _global.unloadGuardSameInstanceMarker;

                    trace("target onLoad same="
                        + (this == _global.unloadGuardSameInstanceTarget)
                        + " marker=" + this.fixtureMarker
                        + " depth=" + this.getDepth());
                    trace("same MovieClip after reactivation="
                        + _global.unloadGuardSameInstancePreserved);
                    trace("marker after reactivation="
                        + (restored == undefined
                            ? "missing"
                            : restored.fixtureMarker));

                    // Remove it again from inside the reactivation's onLoad.
                    // This runs before the first delayed-removal clear action
                    // and distinguishes a reset guard from a stale one.
                    parentClip.gotoAndStop(2);
                }
            };

            this.gotoAndStop(1);
            trace("rewind returned same reference="
                + (this["target"] == _global.unloadGuardSameInstanceTarget));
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
