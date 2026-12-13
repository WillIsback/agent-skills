# Grading rubric

| Level | Definition | Next |
|---|---|---|
| **mastered** | The **what** (what is done), the **why** (the reason, the problem avoided) and at least one **consequence** or **alternative** (what would happen otherwise, what was ruled out and why). Accurate vocabulary, link to the actual project. | Next question. |
| **partial** | The what is right, but the why is vague, recited, or unrelated to the project; or a notable technical inaccuracy. | Learning mode, then the question asked again from another angle. |
| **needs work** | Wrong answer, off topic, or "I don't know". | Learning mode (with an exercise if useful), then the question asked again. |

An answer does not become "mastered" because it is long; a "mastered" answer can fit
in three sentences.

## Example: "Why do you load the model at API startup and not on each request?"

- **needs work**: "Because it's best practice." (no what, no why)
- **partial**: "So that it's faster." (the why is right but vague: faster how,
  compared to what?)
- **mastered**: "The model is deserialized once in FastAPI's `lifespan` and kept in
  memory. Loading it on each request would cost reading and deserializing the file on
  every call — hundreds of milliseconds instead of a few — and would blow up memory
  under load with concurrent copies. The trade-off: slower startup and a restart
  needed to switch model version."

## Example: "Your drift report flags `bureau_balance`. What do you do?"

- **needs work**: "I retrain the model." (reflex without analysis)
- **partial**: "It's distribution drift, it must be monitored." (finding without
  interpretation or action)
- **mastered**: "The share of clients covered by `bureau_balance` goes from 30% to 87%:
  that is a population or collection change, not necessarily a degradation. I first
  check the impact on the score distribution and on the model's important features;
  without a target in production, I cannot measure real performance. If the scores
  drift, I plan a retraining on recent data, otherwise I adjust the alert threshold
  for this feature."
