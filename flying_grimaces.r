/*
 * flying_grimaces.r — Rez source for the Flying Grimaces After Dark module.
 *
 * The actual ADgm code resource (the compiled PEF) is bundled in by the
 * Makefile via Rez's --copy flag, so it doesn't need to appear here.
 */

#include "Types.r"

/* After Dark slider control type — pstring label, min, max, initial, id */
type 'Slid' {
    pstring;
    integer;
    integer;
    integer;
    integer;
};

resource 'Slid' (128) {
    "Number of Grimaces",
    0, 100, 50, 0
};

resource 'Slid' (129) {
    "Speed",
    0, 100, 50, 1
};

resource 'Slid' (130) {
    "Hamburglar Frequency",
    0, 100, 30, 2
};

resource 'STR ' (128) {
    "Flying Grimaces"
};

resource 'STR ' (129) {
    "by maddiedreese · OpenClaw extended universe · "
    "an homage to Berkeley Systems' Flying Toasters (1989)"
};
