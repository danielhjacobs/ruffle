var originalTarget = _global.unloadGuardSameInstanceTarget;
trace("target depth after RemoveObject2=" + originalTarget.getDepth());

// At this point RemoveObject2 has moved the target to a negative depth.
// Use the live placeholder as the receiver: MovieClip.swapDepths rejects
// calls whose receiver is already marked removed. The target is still the
// other operand, so this swaps the original MovieClip back to its old slot.
var placeholder = this.createEmptyMovieClip(
    "depthRestorer",
    _global.unloadGuardSameInstanceDepth
);
trace("placeholder depth before swap=" + placeholder.getDepth());
placeholder.swapDepths(originalTarget);
trace("target depth after swap=" + originalTarget.getDepth());
trace("placeholder depth after swap=" + placeholder.getDepth());

// Install this after the target's initial Load. The rewind should reuse the
// pending target at the original timeline depth and dispatch Load to that
// same MovieClip, which the retained reference and marker verify.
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
