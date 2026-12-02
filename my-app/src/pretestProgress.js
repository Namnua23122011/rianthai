import { questionSets } from './questionSets.js'

export function pretestsComplete(records) {
  return questionSets.every(set => records.some(record => record.chapter_id === set.id && record.total === set.questions.length))
}
