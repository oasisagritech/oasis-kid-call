'use strict';
/* Checks on the virtual kidding pen (sim/pen_sim.cjs): unchanged engine, synthetic voices. */
const test = require('node:test');
const assert = require('node:assert/strict');
const sim = require('./pen_sim.cjs');

test('a small pen gets only right suggestions', () => {
  const [ten] = sim.study({kidsList: [10], seeds: [1, 2]});
  assert.ok(ten.accepted > 0.6 * ten.queries);
  assert.equal(ten.correct, ten.accepted);
});

test('a big pen gets wrong suggestions that pass both gates', () => {
  const [forty] = sim.study({kidsList: [40], seeds: [1]});
  assert.ok(forty.accepted - forty.correct > 0);
});

test('a kid that was never enrolled is still given a name', () => {
  const [twenty] = sim.study({kidsList: [20], seeds: [1, 2, 3]});
  assert.ok(twenty.strangerAccepted > 0);
});
