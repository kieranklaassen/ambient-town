// Renders engine-fixtures.json: what Lilt's own C++ engine emits for a handful
// of settings, so chord-engine.ts (the port) can be held to it. Regenerate from
// a kkfonie checkout:
//
//   c++ -std=c++20 -O2 -I <kkfonie>/Lilt/Source engine-fixtures.cpp -o /tmp/engine-fixtures
//   /tmp/engine-fixtures > engine-fixtures.json
//
// Each case carries its settings twice over: as the C++ `Settings` it ran with
// and as the WebUI parameter record (percentages, a bars choice index) the
// TypeScript side reads.
#include "ChordEngine.h"
#include <cstdio>
#include <string>
#include <vector>

using namespace lilt;

struct Case {
    const char* name;
    Settings settings;
    double startPpq, bpm;
    int samples;
};

static int barsIndex(int bars) { return bars >= 8 ? 3 : bars >= 4 ? 2 : bars >= 2 ? 1 : 0; }

int main() {
    const double rate = 48000;
    std::vector<Case> cases;
    {
        Settings s; // Lilt's defaults: Open, held chords, a light strum.
        cases.push_back({"defaults", s, 0, 120, 24000 * 20});
    }
    {
        Settings s; // The House feel with sevenths: offbeat pulses.
        s.style = 0; s.color = 2; s.rhythm = 4; s.gate = .62; s.strumMs = 0; s.humanize = 5;
        s.width = .3; s.velocity = 100; s.degrees = {0, 3, 5, 4};
        cases.push_back({"house offbeats", s, 0, 123, 24000 * 18});
    }
    {
        Settings s; // Swung eighths, five voices, a wide strum.
        s.color = 3; s.rhythm = 3; s.swing = .37; s.gate = .81; s.strumMs = 27; s.humanize = 12;
        s.scale = 2; s.root = 9; s.degrees = {0, 2, 3, 6};
        cases.push_back({"swung eighths", s, 0, 120, 24000 * 9});
    }
    {
        Settings s; // The Arvo Pärt feel over two bars a chord.
        s.style = 2; s.width = .3; s.gate = .78; s.strumMs = 0; s.humanize = 3; s.bars = 2;
        s.velocity = 68; s.degrees = {0, 1, 2, 3}; s.scale = 1; s.root = 0;
        cases.push_back({"part two bars", s, 0, 96, 30000 * 34});
    }
    {
        Settings s; // Half notes at a full gate: every off lands with the next hit.
        s.rhythm = 1; s.gate = 1; s.strumMs = 80; s.humanize = 0; s.width = .85; s.color = 1;
        cases.push_back({"half notes full gate", s, 0, 120, 24000 * 10});
    }
    {
        Settings s; // Quarter notes, started between hits and between chords.
        s.rhythm = 2; s.gate = .5; s.strumMs = 10; s.humanize = 20; s.width = .1; s.octave = 4;
        s.colors = {0, 2, 3, 5};
        cases.push_back({"quarters from mid bar", s, 5.25, 120, 24000 * 12});
    }
    std::printf("[\n");
    for (size_t index = 0; index < cases.size(); ++index) {
        const auto& c = cases[index];
        const auto& s = c.settings;
        Engine engine;
        std::string events;
        engine.process(s, {c.startPpq, c.bpm, 4, true}, rate, c.samples,
            [&](int sample, int note, int velocity, bool on) {
                char line[64];
                std::snprintf(line, sizeof line, "%s[%d,%d,%d,%d]", events.empty() ? "" : ",", sample, note, velocity, on ? 1 : 0);
                events += line;
            });
        std::printf("{\"name\":\"%s\",\"startPpq\":%.10g,\"bpm\":%.10g,\"rate\":%.10g,\"samples\":%d,\n"
                    " \"parameters\":{\"enabled\":1,\"root\":%d,\"scale\":%d,\"style\":%d,"
                    "\"degree1\":%d,\"degree2\":%d,\"degree3\":%d,\"degree4\":%d,\"color\":%d,"
                    "\"chordColor1\":%d,\"chordColor2\":%d,\"chordColor3\":%d,\"chordColor4\":%d,"
                    "\"octave\":%d,\"rhythm\":%d,\"bars\":%d,\"width\":%.10g,\"gate\":%.10g,\"swing\":%.10g,"
                    "\"strum\":%.10g,\"humanize\":%.10g,\"velocity\":%d,\"voiceLeading\":%d},\n"
                    " \"events\":[%s]}%s\n",
                    c.name, c.startPpq, c.bpm, rate, c.samples,
                    s.root, s.scale, s.style, s.degrees[0], s.degrees[1], s.degrees[2], s.degrees[3], s.color,
                    s.colors[0], s.colors[1], s.colors[2], s.colors[3],
                    s.octave, s.rhythm, barsIndex(s.bars), s.width * 100, s.gate * 100, s.swing * 100,
                    s.strumMs, s.humanize, s.velocity, s.voiceLeading ? 1 : 0,
                    events.c_str(), index + 1 < cases.size() ? "," : "");
    }
    std::printf("]\n");
}
