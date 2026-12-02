import { useEffect, useRef, useState } from 'react'
import { questionSets } from './questionSets'
import { thaiNumber } from './format'
import ScoreSave from './ScoreSave'
import './QuestionPage.css'

export default function PretestPage({ records, loading, error, onReload, onSaved }) {
  const [chapter, setChapter] = useState(0)
  const [busy, setBusy] = useState(false)
  const set = questionSets[chapter]
  const completed = records.find(row => row.chapter_id === set.id)
  if (loading || error) return <section className="question-sheet"><h1>แบบทดสอบก่อนเรียน</h1><p role="status">{loading ? 'กำลังตรวจสอบผลก่อนเรียน…' : 'ตรวจสอบผลก่อนเรียนไม่ได้ กรุณาตรวจสอบการเชื่อมต่อแล้วลองใหม่'}</p>{error && <button className="primary-button" onClick={onReload}>ลองอีกครั้ง</button>}</section>
  return <section className="question-page">
    <div className="page-heading"><div><p className="eyebrow">สำรวจความรู้ก่อนเริ่มเรียน</p><h1>แบบทดสอบก่อนเรียน</h1><p>ทำครบทั้ง ๓ บทและบันทึกคะแนน เพื่อเปิดสไลด์บทเรียน เกมจับคู่ และแบบฝึกหัด ไม่กำหนดคะแนนผ่าน</p><p>แต่ละบทบันทึกครั้งแรกเพียงครั้งเดียว และไม่แสดงเฉลยระหว่างทำ</p></div></div>
    <nav className="question-set-picker" aria-label="เลือกบทก่อนเรียน">{questionSets.map((item, index) => <button key={item.id} disabled={busy} className={chapter === index ? 'primary-button' : 'secondary-button'} onClick={() => setChapter(index)} aria-pressed={chapter === index}>บทที่ {thaiNumber(index + 1)} · {records.some(row => row.chapter_id === item.id) ? 'บันทึกแล้ว' : `${thaiNumber(item.questions.length)} ข้อ`}</button>)}</nav>
    {completed ? <div className="question-sheet"><h2>{set.title}</h2><p className="question-score">{thaiNumber(completed.score)} / {thaiNumber(completed.total)} คะแนน</p><p role="status">บันทึกผลก่อนเรียนบทนี้แล้ว</p>{records.length === questionSets.length ? <p>พร้อมแล้ว เลือกบทเรียน เกมจับคู่ หรือแบบฝึกหัดจากเมนูได้เลย</p> : <p>เลือกบทที่ยังไม่ได้ทำเพื่อทำแบบทดสอบต่อ</p>}</div> : <PretestAttempt key={set.id} set={set} onSaved={onSaved} onBusy={setBusy} />}
  </section>
}

function PretestAttempt({ set, onSaved, onBusy }) {
  const [answers, setAnswers] = useState([])
  const [selected, setSelected] = useState(null)
  const [attempt, setAttempt] = useState(null)
  const heading = useRef(null)
  const index = answers.length
  useEffect(() => { heading.current?.focus() }, [index])
  useEffect(() => () => onBusy(false), [onBusy])
  function next() {
    if (selected === null || attempt) return
    const nextAnswers = [...answers, selected]
    if (nextAnswers.length === set.questions.length) {
      onBusy(true)
      setAttempt({ id: crypto.randomUUID(), type: 'pretest', chapterId: set.id, answers: nextAnswers })
    } else { setAnswers(nextAnswers); setSelected(null) }
  }
  if (attempt) return <div className="question-sheet"><h2>ส่งคำตอบก่อนเรียนแล้ว</h2><p>รอให้บันทึกคะแนนสำเร็จก่อนเปลี่ยนหน้า</p><ScoreSave attempt={attempt} onSaved={onSaved} /></div>
  const question = set.questions[index]
  return <div className="question-sheet"><p className="eyebrow">{set.title}</p><p>ข้อ {thaiNumber(index + 1)} จาก {thaiNumber(set.questions.length)}</p><progress className="question-progress" value={index} max={set.questions.length} aria-label="จำนวนข้อที่ตอบแล้ว" /><h2 ref={heading} tabIndex={-1}>{question.prompt}</h2>
    <div className="answers" role="group" aria-label="คำตอบก่อนเรียน">{question.options.map((option, optionIndex) => <button key={option} className={`answer ${selected === optionIndex ? 'question-selected' : ''}`} aria-pressed={selected === optionIndex} onClick={() => setSelected(optionIndex)}><span>{['ก', 'ข', 'ค', 'ง'][optionIndex]}</span>{option}</button>)}</div>
    <div className="question-actions"><button className="primary-button" disabled={selected === null} onClick={next}>{index === set.questions.length - 1 ? 'ส่งคำตอบและบันทึกคะแนน' : 'บันทึกคำตอบและข้อต่อไป'}</button></div>
  </div>
}
