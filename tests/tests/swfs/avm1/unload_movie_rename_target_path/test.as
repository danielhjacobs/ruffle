stop();

var orig = this.createEmptyMovieClip("a", 1);
orig.mark = "A";
orig.onUnload = function() {
    trace("onUnload " + this.mark);
};

orig.unloadMovie();
orig._name = "z";

var c = this.createEmptyMovieClip("a", 2);
c.mark = "C";
c.onUnload = function() {
    trace("onUnload " + this.mark);
};

var checkId = setInterval(function() {
    clearInterval(checkId);

    var renamed = _root.z;
    var replacement = _root.a;

    trace("renamed original exists=" + (renamed != undefined));
    trace("renamed original mark=" + (renamed != undefined ? renamed.mark : "missing"));
    trace("replacement exists=" + (replacement != undefined));
    trace("replacement mark=" + (replacement != undefined ? replacement.mark : "missing"));

    trace("UNLOAD_MOVIE_RENAME_TARGET_PATH_COMPLETE");
}, 500);
