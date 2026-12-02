import test from 'node:test'
import assert from 'node:assert/strict'
import { pretestsComplete } from './pretestProgress.js'

const complete = [
  { chapter_id: 'thai-preservation', total: 8, score: 0 },
  { chapter_id: 'thai-consonants', total: 7, score: 0 },
  { chapter_id: 'thai-history', total: 10, score: 0 },
]
test('requires all three different pretests, including for returning learners', () => {
  assert.equal(pretestsComplete([]), false)
  assert.equal(pretestsComplete(complete.slice(0, 2)), false)
  assert.equal(pretestsComplete([complete[0], complete[0], complete[0]]), false)
  assert.equal(pretestsComplete([...complete.slice(0, 2), { chapter_id: 'thai-history', total: 1 }]), false)
})
test('zero scores still unlock once all chapters are submitted', () => {
  assert.equal(pretestsComplete(complete), true)
})
