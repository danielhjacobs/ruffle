stop();

var host = this;
var clip = host.createEmptyMovieClip("target", 1);
clip.marker = "pending-removal-instance";

var unloadCalls = 0;
clip.onUnload = function() {
    unloadCalls++;
    trace("onUnload before swap depth=" + this.getDepth());
    trace("onUnload before swap marker=" + this.marker);

    // Unlike placeholder.swapDepths(pendingClip), this requests a valid
    // positive script depth on the pending clip itself.
    this.swapDepths(100);

    trace("onUnload after self swap depth=" + this.getDepth());
    trace("onUnload after self swap parent=" + (this._parent == host));
    trace("onUnload after self swap marker=" + this.marker);
};

clip.removeMovieClip();
trace("removeMovieClip returned");

var frames = 0;
host.onEnterFrame = function() {
    frames++;
    if (frames == 5) {
        var depth100 = host.getInstanceAtDepth(100);

        trace("final onUnload calls=" + unloadCalls);
        trace("depth 100 contains original=" + (depth100 == clip));
        trace("saved reference parent preserved=" + (clip._parent == host));
        trace("saved reference depth=" + clip.getDepth());
        trace("saved reference marker=" + clip.marker);
        trace("host.target is original=" + (host.target == clip));
        trace("P2_PENDING_SWAP_DEPTHS_COMPLETE");

        delete this.onEnterFrame;
        fscommand("quit");
    }
};
