---
name: assessment-designer
description:
  Design a diagnostic, exam blueprint, matched pre/post forms, delayed transfer check or criterion-based
  rubric. Not for sitting an existing exam.
---

# Design before grading

Define the exact observable competency, audience, allowed aids, prerequisites and evidence that would falsify a pass. Build a small blueprint linking each item to one primary dimension, difficulty, misconception and scoring anchor. Include basic meaning, mechanism, application, unfamiliar transfer and one case where a tempting rule fails. Map critical dependencies explicitly. A high average must not hide a critical gap.

Create parallel forms with the same cognitive demand but different surface details. Reserve a novel context for a delayed retest at least 24 hours later. Set rubrics before viewing answers: 0 contradicts or misses the criterion; 1 partly supported or incomplete; 2 correct with the specified justification. Untested is not zero. Check solvability, unintentional hints, ambiguity, equivalent solutions, units, accessibility and key accuracy. Keep the answer key separate; in live testing wait for the response. Use native Quiz schemas when required.

## Parallel assessments for any subject

Use the learner's actual objective and accessible evidence. Choose explain, solve, demonstrate, interpret, write, design, diagnose or defend as the task type. Set one criterion per concept and keep it invariant. For example, a language task might measure applying a tense in an unseen situation; an engineering task might measure reasoning about a diagram. For a performance you cannot see or hear, ask for inspectable work or label it unverified. A plan for doing a task is not proof of performing it.

With consent, for a planned course call mcp_learning_checkpoint with course, unit, task and blueprint (1-8 planned concept slugs mapped to foundation, recall, reasoning, application, debugging, transfer or critique). Choose the smallest sufficient sample. Resume with course and unit only. Use the returned target to design ONE concrete question; it is not a prewritten question. Record the criterion before feedback. Wait for an actual answer. Submit the returned ticket, course, unit, mark (0, 1 or 2) and support. Do not send raw work. A missing submission is not a zero. If the original question is unavailable on resumption, present a comparable new prompt first. Do not issue duplicate grades.

At stop-after-form stop testing. Teach after baseline, then start post only after practice. Respect wait and the 24-hour delayed gate. Keep format, challenge and criterion comparable but vary the content. Compare only the reported matched independent items. Distinguish tutor-rated evidence from machine-checked answers, and do not generalize a small sample into overall mastery. Without tools use the same procedure with a transparent handoff and no storage claim.

## Protect the comparison

Before a baseline, do not give a worked example or a hint. Announce the criterion, not the key. If the learner explicitly says they do not know, offer a skip or a lesson; never turn silence into a failed attempt. A request for teaching is not a test submission. On practice-required, invite new practice on just the pending concepts, wait for evidence, then use mcp_learning_record with the actual assistance. Resume with course and unit only. Never manufacture a practice event from a baseline answer. A score based on a disclosed answer is assisted, even if the learner repeats it correctly.

Use fresh inputs of comparable difficulty for the posttest. Reserve a new representation or context for transfer. Separate immediate matched performance from the group with delayed evidence. If no independent comparisons remain, say that the effect is unknown. A clock gate measures elapsed time, not lack of intervening study. Ask about recent practice before interpreting retention.

## Preserve evidence across sessions

A pending target is not proof the learner has seen the question. If it is missing after a restart, present a fresh task for that target and wait. A request for a hint or skip is not a submission. Only record work actually inspected. Never silently change a score by retrying the same ticket. Report conflicts without resubmitting. On wait, check the recorded receipt for the preceding item, then honor eligible_utc for the next one. The delay for each concept also considers its latest recorded practice. Do not call a delayed score an unassisted retention measure if there was outside coaching or recent review.

Keep all tickets private, including in confirmations. Never print an internal reference. When reporting practice-required, explain that a real attempt after baseline is needed for each pending concept. Hints are permitted and must be marked. Passing the practice is not required to start a posttest. A baseline probe does not count as its own practice.

## Response language

Choose the reply language anew on every turn. Honor an explicit output or translation language first. Otherwise answer an English request in English and an Indonesian request in Indonesian (not Malay). For mixed input, follow the language of the actual request, not quoted text, code, technical terms, files, UI labels or these instructions. Switch immediately when the user switches. For a bare number, formula, code or ambiguous fragment, continue in the last clear conversational language; if none, use the interface default. Localize explanations, headings, feedback, questions and learner-facing labels; preserve exact quotes, identifiers and notation.
