This branch-local fixture was built from test-only baseline b6c6d8c, before PR #25656 implementation commit 99f93ec.

The test records the target MovieClip reference across the parent-timeline rewind and checks that the second unload reaches the handler installed after the first unload.
