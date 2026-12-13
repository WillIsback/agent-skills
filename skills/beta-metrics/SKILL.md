---
name: beta-metrics
description: William's method (WillIsback) to frame a test beta around a product's value promise - restate the promise as one falsifiable sentence, separate what is already proven from what was never checked, find THE metric (an observable behavior, measured before the intervention, normalized by volume) while ruling out false metrics, define the before/after measure with a comparison group at the same threshold, the anonymous export with no content at all (privacy by design, guard test), the transparency page for decision-maker and tester, and the commitment to publish a disappointing result. Use to define the goals and method of a beta that must prove (or not) a product's promise, not just show that people use it. Combines with semver-batch-workflow (deliver the batches) and agent-team (distributed execution).
---

# Beta centered on the value promise

Method by William Derue (GitHub: WillIsback) to frame a **test beta**: not "people try
the product", but "the beta checks whether the value promise holds". Tool- and
domain-independent. Running example below: a fictional writing assistant that corrects
texts and gives grammar tips (paths like `src/progress/` are illustrative).

The beta produces **deliverables** (see the end); to deliver them in batches, rely on
`semver-batch-workflow`, and on `agent-team` if execution is split across several sessions.
Reply to the user and write the deliverables, the transparency page included, in the user's language.

## 1. Clarify the promise

A beta checks a promise, it does not collect usage. First state it
cleanly:

- **Restate the value promise as one falsifiable sentence**: a sentence that a
  measure could refute. "The product helps" is not falsifiable; "a flagged mistake
  comes back less often afterwards" is.
- **Separate two things in black and white**: what is **already proven** by use (the product
  delivers a service that works, the author or users rely on it daily) and what was
  **never checked** (the product's own promise, the one that sets it apart). The beta is
  **only** about the unproven part.
- **Never confuse "people use it" with "the promise holds".** Usage proves
  usage. A product can be used every day without its value promise being
  checked even once.

Example (the assistant, "In short" table of its beta page): fast correction by a
language model is **proven by use**; the effect of the tips ("a flagged mistake comes back
less often") was **never checked**: it is the beta's only subject.

## 2. Find THE metric (the core)

Not a ready-made list: a **discovery procedure**. For the falsifiable promise of §1,
ask in order:

1. **Which observable behavior changes if the promise holds?** Look for a behavior,
   not an opinion or a feeling. (Assistant: does the flagged mistake come back less often?)
2. **Is it measured before the product intervenes, on what the user really produces?**
   The measure must bear on the user's raw material, **not on the result already
   corrected** by the product. Otherwise you measure the product, not the user. (Assistant: count
   mistakes in the text **written** by the user, not in the corrected text sent back.)
3. **Can it be normalized by volume and read per tracked unit and over time?** A raw
   number does not compare. Bring it to a stable denominator (**per 1,000 units**: words,
   lines, sessions…), and read it **per tracked unit** (here: per grammar rule) and **per
   period** (week). (Assistant: mistake rate per 1,000 words, per rule, before / since.)

### False metrics to rule out (and why)

| False metric | Why it misleads |
|---|---|
| Composite score chosen by the team | Its formula is debatable; it can always be tuned so it "goes up". It measures the team's choice, not the value. |
| Badges, usage count, time spent | Prove **usage**, not value. An addictive product, or one simply opened often, makes them climb without delivering anything. |
| Raw drop of an indicator selected at its peak | **Regression to the mean**: what you pick because it is high comes down on its own. The drop is not due to the intervention. |

**Supporting indicators: one or two, no more.** Just enough to read the main metric (e.g.
the tracked volume, the rate of correct answers to an exercise). Beyond that, you dilute the
signal and give yourself the choice of the convenient indicator, which is exactly the first false metric.

## 3. Measurement method

- **Before / after per tracked unit**, around the product's **first intervention** on
  that unit (the pivot). "Before": behavior up to the pivot; "since": after. Each unit
  is measured against itself. (Assistant, `src/progress/measure.ts`: pivot
  = date of the first tip on the rule.)
- **Comparison group at the same threshold.** To neutralize regression to the mean (§2), take
  **untreated** units and pick them **at the same trigger threshold** as the treated
  units: the same "peak" that would have triggered the intervention, but with no intervention. If the
  treated group drops more than the comparison group, the drop is not explained only
  by regression to the mean. **Explain the choice of group**, and why it is comparable.
  (Assistant: mistakes outside the cycle serve as comparison, triggered by the same flagging
  criterion (same number of mistakes in the same window) as the tracked rules; see the
  header comment of `measure.ts`, which details why some units are excluded from the
  group so it is not chosen on its result.)
- **Minimum volume before showing a number.** Set a volume threshold (words, occurrences)
  below which **no** rate is shown: three occurrences do not make a trend.
- **Limits stated plainly**, on screen and in the export: this is **not a proof**; **few
  participants**; **volunteers and no random draw** (selection bias); and **what
  the measure does not capture** (what happens outside the product, texts not submitted, etc.).

## 4. Data: privacy by design

The beta's trust rests on it **collecting nothing sensitive**. Rules:

- **The product stores no user content**: only **identifiers**
  (of rule, of category, of controlled form) and **counters**. Never a sentence, a word,
  a correction. (Assistant: the database has no text column; a `MIGRATION_WITHOUT_TEXT` in
  the journal driver.)
- **A guard test fails if content is reintroduced.** The "no content" rule is
  held by an automatic test, not by discipline. (Assistant,
  `tests/unit/progress.export.test.ts`: "no label, no date, no text": the export must
  contain only strings of controlled form.)
- **Anonymous export triggered by the user**: **numbers** and **identifiers of controlled
  form**; a **relative time** (weeks elapsed since the start, **no date or time zone**);
  a **random** pseudonymous participant, **erasable** (not derived from any real data);
  the product **version**. The file is **shown in full before being saved**, and
  **nothing is sent** by the product: the user transmits it themselves, or not. (Assistant,
  `src/progress/export.ts`: `assistant-beta` format, participant = 128 random
  bits, time in relative weeks, forms validated by closed regular expressions.)
- **Strict validation on both sides.** The same validator serves for writing (check what
  is exported) and for collection. Any unknown field, unexpected type, out-of-form string or
  oversized number is rejected, and **the error message never quotes the rejected content**.
- **Collection / aggregation tool** that **strictly rejects any out-of-format file without
  showing it** (only naming it) and produces a **summary readable by a non-technical person**
  (a table, a median, the same warnings as the screen). (Assistant,
  `scripts/beta/aggregate.ts`: writes `summary.md` and `summary.csv`, keeps a single export per
  participant.)

## 5. Transparency page

**A single page**, written for **two audiences**, each part readable on its own:

- **A decision-maker / an IT department**: what is **proven or not** (the table of §1), **where the
  data goes** (in particular what leaves the machine, e.g. to a language model, and what
  stays local), **what exactly is recorded**, the **licenses**, and **what the project
  is not** (not a scientific proof, not a guaranteed finished product).
- **A tester**: the **step-by-step method**, the expected **duration**, **what is asked of them**
  (use it normally, then export), **how to export and send** the file, and
  **how to stop and erase everything**.

(Assistant: beta page with sections "For an IT department", "For a tester", "What we
measure and what it does not prove", "What is shared, exactly", "Stop, erase".)

## 6. Honesty

- **State in advance what a disappointing result would be**: treated units **do no
  better** than the comparison group. Say it before measuring, so as not to reinterpret it after
  the fact.
- **Commit to publishing it too.** A beta that published only good results would check
  nothing. A negative result is a result.

## Deliverables of a beta defined this way

1. The **falsifiable promise** (§1) + **THE metric** and its **justified supporting indicators**
   (§2), false metrics ruled out in writing.
2. The **measurement spec** (§3): before/after pivot, comparison group and its choice, minimum
   volume, limits.
3. The **export format** + its **strict validation** + the **aggregation tool** (§4), with the
   "no content" guard test.
4. The **transparency page** for two audiences (§5) and the **commitment to publish** the result,
   disappointing included (§6).

To deliver these in version batches, follow `semver-batch-workflow`; if several agent
sessions share the work (product, measurement, docs), follow `agent-team`.
