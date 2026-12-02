# เรียนไทย

React + Vite learning dashboard with Thai slideshows, exercises, and a matching game. Opens directly without login.

## Run locally

```powershell
npm install
npm run dev
```

Run `npm run build` to create production files in `dist`.

## Learning data

Slide completion and custom lesson titles are stored in this browser's local storage. Data does not sync between devices. Exercises show feedback and scores for the current attempt.

Quiz scores are saved to Supabase through anonymous sessions without a login screen. See [SCORES-SETUP.md](./SCORES-SETUP.md) for setup, viewing scores, and database checks. The previous account records remain preserved and are not used for local lesson progress.

Students must finish and save all three chapter pretests before opening slideshows, matching games, or exercises. Pretests reuse the same 25 questions and preserve each chapter's first score in Supabase. Completion persists for the same browser visitor; no passing score is required.

## Content

- Slideshow metadata: `src/learning.js` and the three slide modules.
- Slide images: `public/lessons`.
- Exercise questions and answer keys: `src/questionSets.js`.
- Lesson titles can be customized through **แก้ไขชื่อบทเรียน**.

Students view each chapter's slides and confirm completion to unlock the next. Repeating a lesson does not award duplicate points.

## Verification

```powershell
npm run build
node --test src/pretestProgress.test.js src/questionSets.test.js src/learningProgress.test.js src/matchingCards.test.js
```
