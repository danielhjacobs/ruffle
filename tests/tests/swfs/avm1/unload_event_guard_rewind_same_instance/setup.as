if (_global.unloadGuardSameInstancePhase == undefined) {
    _global.unloadGuardSameInstancePhase = 0;
    _global.unloadGuardSameInstanceUnloadCalls = 0;
    _global.unloadGuardSameInstanceMarker = "frame-three-instance";
    _global.unloadGuardSameInstanceTarget = undefined;

    stop();

    this.onEnterFrame = function() {
        if (_global.unloadGuardSameInstancePhase != 0) {
            return;
        }

        _global.unloadGuardSameInstancePhase = 1;
        delete this.onEnterFrame;

        trace("UNLOAD_GUARD_SAME_INSTANCE_START");

        // Advance through frame 2 so that the frame-1 child is genuinely
        // removed, then obtain the distinct child placed on frame 3.
        this.gotoAndStop(3);

        var captured = this["target"];
        if (captured == undefined) {
            trace("FAIL: no target on frame 3");
            trace("UNLOAD_GUARD_SAME_INSTANCE_FAILED");
            return;
        }

        captured.fixtureMarker = _global.unloadGuardSameInstanceMarker;
        _global.unloadGuardSameInstanceTarget = captured;
        trace("captured frame-3 marker=" + captured.fixtureMarker);

        // Rewind across frame 2's RemoveObject2. The final frame-1 placement
        // has the same character ID and depth, so Flash should reactivate the
        // existing frame-3 MovieClip rather than instantiate a replacement.
        // No onUnload method is installed yet: this removal must still mark
        // the instance as having received its unload event.
        this.gotoAndStop(1);

        var restored = this["target"];
        var sameInstance = restored == _global.unloadGuardSameInstanceTarget;
        var markerPreserved = restored != undefined
            && restored.fixtureMarker == _global.unloadGuardSameInstanceMarker;

        trace("same MovieClip reference after rewind=" + sameInstance);
        trace("dynamic marker after rewind="
            + (restored == undefined ? "missing" : restored.fixtureMarker));

        // Install the handler only after the original instance has been
        // reactivated. Removing it again should dispatch onUnload exactly once.
        MovieClip.prototype.onUnload = function() {
            if (this._name == "target") {
                _global.unloadGuardSameInstanceUnloadCalls++;
                trace("target onUnload "
                    + _global.unloadGuardSameInstanceUnloadCalls
                    + " marker=" + this.fixtureMarker);
            }
        };

        this.gotoAndStop(2);

        var removed = this["target"] == undefined;
        trace("target removed on second pass=" + removed);
        trace("onUnload calls after second removal="
            + _global.unloadGuardSameInstanceUnloadCalls);

        if (sameInstance && markerPreserved && removed
            && _global.unloadGuardSameInstanceUnloadCalls == 1) {
            trace("UNLOAD_EVENT_GUARD_SAME_INSTANCE_COMPLETE");
        } else {
            trace("UNLOAD_EVENT_GUARD_SAME_INSTANCE_FAILED");
        }
    };
}
