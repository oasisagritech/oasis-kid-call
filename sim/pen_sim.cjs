'use strict';
/* Virtual kidding pen for Kid Call: many kids, each with its own synthetic voice, enrolled on day 1
   and called again on day 3, through the unchanged engine (analyze + rank with its default gates).

   The voices follow the same harmonic-tone recipe as the engine's own fixtures (engine.js sample()),
   with each kid's pitch, rise, length and timbre drawn at random, and call-to-call wobble of the
   size the fixtures use. Barn noise is white noise plus a fan hum. It is a model of the question,
   not of goats: real calls vary in ways these tones do not.

     node sim/pen_sim.cjs          # about a minute; writes sim/results/pen_sim.json
*/
const fs = require('node:fs');
const path = require('node:path');
const KC = require('../website/products/kid-call/engine.js');

const RATE = 8000;

function rng(seed) {
  let s = (seed >>> 0) || 1;
  return () => ((s = (Math.imul(1664525, s) + 1013904223) >>> 0) / 4294967296);
}
function gauss(r) {
  return Math.sqrt(-2 * Math.log(r() + 1e-12)) * Math.cos(2 * Math.PI * r());
}

/* One kid's voice: the parameters sample() keeps per fixture voice. */
function drawKid(r, id) {
  return {id, base: 450 + 350 * r(), sweep: -70 + 160 * r(), length: .5 + .3 * r(), h2: .25 + .2 * r()};
}

/* One call: the sample() recipe with random rather than seed-sinusoid wobble, plus barn noise. */
function call(kid, r, noise = 0, hum = 0) {
  const shift = 1 + .031 * (2 * r() - 1), duration = kid.length + .015 * (2 * r() - 1);
  const samples = new Float32Array(Math.round((duration + .12) * RATE));
  let phase = 0;
  for (let i = 0; i < samples.length; i++) {
    const t = i / RATE - .06, u = t / duration;
    let value = 0;
    if (u >= 0 && u <= 1) {
      const f = shift * (kid.base + kid.sweep * Math.sin(u * Math.PI) + 7 * Math.sin(25 * t));
      phase += 2 * Math.PI * f / RATE;
      const env = Math.min(1, u * 10, (1 - u) * 9);
      value = env * (.45 * Math.sin(phase) + kid.h2 * .45 * Math.sin(2 * phase) + .10 * Math.sin(3 * phase));
    }
    value += .003 * (2 * r() - 1) + noise * gauss(r) + hum * Math.sin(2 * Math.PI * 100 * i / RATE);
    samples[i] = value;
  }
  return samples;
}

/* Enroll `enrolled` kids (3 calls each on day 1); query every kid of the pen on day 3, including
   `strangers` that were never enrolled (born later, or from the next pen). */
function runPen({kids = 10, strangers = 2, seed = 1, noise = 0, hum = 0, options = {}} = {}) {
  const r = rng(seed);
  const pen = Array.from({length: kids + strangers}, (_, i) => drawKid(r, 'kid' + (i + 1)));
  const enrolled = pen.slice(0, kids);
  const templates = [];
  for (const kid of enrolled) {
    for (let k = 0; k < 3; k++) {
      templates.push({kidId: kid.id, sessionId: 'enroll-' + k, recordingId: kid.id + '-e' + k,
        recordedAt: '2027-02-01T08:00:00Z', analysis: KC.analyze(call(kid, r, noise, hum), RATE)});
    }
  }
  const out = {queries: 0, unusable: 0, accepted: 0, correct: 0, strangerQueries: 0, strangerAccepted: 0};
  for (const kid of pen) {
    for (let k = 0; k < 2; k++) {
      const analysis = KC.analyze(call(kid, r, noise, hum), RATE);
      const res = KC.rank(analysis, templates, {sessionId: 'query-' + k, recordingId: kid.id + '-q' + k,
        recordedAt: '2027-02-03T08:00:00Z'}, options);
      const known = enrolled.includes(kid);
      if (known) out.queries++; else out.strangerQueries++;
      if (!analysis.usable) { if (known) out.unusable++; continue; }
      if (res.status !== 'candidate') continue;
      if (known) { out.accepted++; if (res.candidate === kid.id) out.correct++; }
      else out.strangerAccepted++;
    }
  }
  return out;
}

function study({kidsList = [4, 10, 20, 40], seeds = [1, 2, 3, 4, 5], noise = 0, hum = 0} = {}) {
  return kidsList.map(kids => {
    const t = {queries: 0, unusable: 0, accepted: 0, correct: 0, strangerQueries: 0, strangerAccepted: 0};
    for (const seed of seeds) {
      const o = runPen({kids, strangers: Math.max(2, Math.round(kids / 5)), seed, noise, hum});
      for (const k in t) t[k] += o[k];
    }
    const pct = (n, d) => d ? Math.round(1000 * n / d) / 10 : null;
    return {kids, ...t,
      suggestedPct: pct(t.accepted, t.queries),
      wrongPerHundredSuggestions: pct(t.accepted - t.correct, t.accepted),
      strangerGivenAKidPct: pct(t.strangerAccepted, t.strangerQueries)};
  });
}

function main() {
  const report = {note: 'Synthetic tones through the unchanged Kid Call engine; not goats.', quiet: study(),
    barn: study({noise: .02, hum: .05}), noisy: study({noise: .05, hum: .1})};
  for (const [name, rows] of Object.entries(report)) {
    if (name === 'note') continue;
    console.log(name);
    for (const s of rows)
      console.log(`  ${String(s.kids).padStart(2)} kids: suggested ${s.suggestedPct}% of calls, ` +
        `${s.wrongPerHundredSuggestions} wrong per 100 suggestions, unenrolled kid given a name ${s.strangerGivenAKidPct}%`);
  }
  const file = path.join(__dirname, 'results', 'pen_sim.json');
  fs.mkdirSync(path.dirname(file), {recursive: true});
  fs.writeFileSync(file, JSON.stringify(report, null, 2) + '\n');
  console.log('wrote', file);
  return report;
}

module.exports = {drawKid, call, runPen, study, RATE};
if (require.main === module) main();
