var originalTarget = _global.unloadGuardSameInstanceTarget;
trace("target depth after RemoveObject2=" + originalTarget.getDepth());

// At this point RemoveObject2 has marked the clip pending and moved it to a
// negative depth, but delayed unload actions from this frame have not run.
// Put a placeholder at its old positive AVM depth and swap the *same target*
// back into that slot while it is still eligible for swapDepths.
var placeholder = this.createEmptyMovieClip(
    "depthRestorer",
    _global.unloadGuardSameInstanceDepth
);
trace("placeholder depth before swap=" + placeholder.getDepth());
originalTarget.swapDepths(placeholder);
trace("target depth after swap=" + originalTarget.getDepth());
trace("placeholder depth after swap=" + placeholder.getDepth());

// Install this after the target's initial Load. The rewind should reuse the
// pending target at the original timeline depth and dispatch Load to that
// same MovieClip, which is what the retained reference and marker verify.
MovieClip.prototype.onLoad = function() {
    if (this._name == "target") {
        _global.unloadGuardSameInstanceLoadCalls++;
        var currentTarget = this._parent["target"];

        _global.unloadGuardSameInstancePreserved =
            this == _global.unloadGuardSameInstanceTarget
            && currentTarget == _global.unloadGuardSameInstanceTarget;
        _global.unloadGuardSameInstanceMarkerPreserved =
            this.fixtureMarker == _global.unloadGuardSameInstanceMarker;

        trace("target onLoad same="
            + (this == _global.unloadGuardSameInstanceTarget)
            + " marker=" + this.fixtureMarker
            + " depth=" + this.getDepth());
        trace("same MovieClip after reactivation="
            + _global.unloadGuardSameInstancePreserved);
        trace("marker after reactivation="
            + (currentTarget == undefined
                ? "missing"
                : currentTarget.fixtureMarker));
    }
};

this.gotoAndStop(1);
trace("frame-2 script returned after rewind; same reference="
    + (this["target"] == _global.unloadGuardSameInstanceTarget));
