stop();

var original = this.createEmptyMovieClip("a", 1);
original.mark = "A";
original.onUnload = function() {
    trace("onUnload " + this.mark);
};

original.unloadMovie();
original._name = "z";

var c = this.createEmptyMovieClip("a", 2);
c.mark = "C";
c.onUnload = function() {
    trace("onUnload " + this.mark);
};

var frames = 0;
this.onEnterFrame = function() {
    frames++;

    if (frames == 4) {
        var renamed = _root.z;
        var replacement = _root.a;

        trace("renamed original exists=" + (renamed != undefined));
        trace("renamed original mark=" + (renamed != undefined ? renamed.mark : "missing"));
        trace("replacement exists=" + (replacement != undefined));
        trace("replacement mark=" + (replacement != undefined ? replacement.mark : "missing"));

        trace("UNLOAD_MOVIE_RENAME_TARGET_PATH_COMPLETE");
        delete this.onEnterFrame;
    }
};
