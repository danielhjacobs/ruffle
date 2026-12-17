var savedChild = this.savedChild;
trace("clipEvent onUnload self marker="
    + this.savedTarget.marker);
trace("clipEvent onUnload child exists="
    + (savedChild != undefined));
trace("clipEvent onUnload child has savedGrandchild="
    + savedChild.hasOwnProperty("savedGrandchild"));
