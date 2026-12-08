# Kid Call: virtual kidding pen

Asks the question a real pen will ask, before any goats are recorded: what happens to the
suggestions as the pen fills up, and when a kid calls that was never enrolled? Each virtual kid
gets its own voice, built with the same harmonic-tone recipe as the engine's fixtures
(`engine.js` `sample()`): its own pitch, rise, call length and timbre. Each call varies by as much
as the fixtures vary. The kids are enrolled with three calls each on day 1 and called again twice
on day 3. The unchanged engine (`analyze` and `rank`, default gates: distance 0.55, margin 0.10)
makes or withholds every suggestion.

    node --test sim/pen-sim.test.cjs     # a few seconds
    node sim/pen_sim.cjs                 # about a minute; writes results/pen_sim.json

These are tones, not goats. Real calls vary in ways the tones do not (age, hunger, distress,
distance), so the numbers show the shape of the problem, not field performance.

## What it found (2026-12-08)

Five pens of each size, two calls per kid on day 3, quiet recording:

| Kids enrolled | Calls given a suggestion | Wrong per 100 suggestions | Unenrolled kid given a name |
| --- | --- | --- | --- |
| 4 | 85% | 0 | 30% |
| 10 | 78% | 0 | 25% |
| 20 | 81% | 5.6 | 33% |
| 40 | 67% | 12 | 43% |

With barn noise (white noise and a fan hum) the numbers hardly moved; the engine's usability gates
either reject a call or the features survive.

1. **A kid that was never enrolled is often given a name.** A kid born after enrolment, or one from
   the next pen, was named in about one call in three. Its voice is new, but in a pen of 20 or 40
   voices one of them is usually close enough to pass both gates. The protocol already asks the
   handler to confirm every kid independently. The simulation says that step must stay, and that
   the field study must include unenrolled kids, as the protocol plans (one animal kept back).
2. **Wrong suggestions grow with pen size.** None at 4 or 10 kids, about 5 in 100 at 20, about
   12 in 100 at 40. The margin gate removes some of them, at the cost of fewer suggestions. Start
   the field study with a small group, as the README says, and report results by group size.
3. **Noise was not the limit.** In this model, crowding was. Real barns will add overlap and
   distress calls that these tones do not cover.

## Assumptions

| Item | Value |
| --- | --- |
| Voices | pitch 450–800 Hz, rise −70 to +90 Hz, call 0.5–0.8 s, second harmonic 0.25–0.45 |
| Call-to-call wobble | pitch ±3.1%, length ±0.015 s (as in the engine's fixtures) |
| Enrolment | 3 calls per kid on day 1; queries 2 calls per kid on day 3 |
| Unenrolled kids | one for every five enrolled (at least 2) |
| Barn noise | white noise σ 0.02 or 0.05 and a 100 Hz hum of 0.05 or 0.1 (calls peak near 0.5) |
