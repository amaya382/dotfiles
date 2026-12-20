# Prose rules: English

English-specific rules for technical prose.
Rules for all prose live in the prose rule (`prose.md`), and language-independent rules (authorial stance, paragraphs, rigor, hierarchy, figures, examples, honesty) live in `prose-common.md`; neither is repeated here.

## 1. Voice and Stance

- Do not address the reader as "you" when making arguments; use a role name (developer, reader). Reserve "you" for entry-level framing or closing invitations.
- Use terms established in the field. Do not substitute near-synonyms (a push notification is *delivered*, not *shipped*).
- Do not repurpose technical-sounding words in non-technical contexts. Prefer plain verbs.

## 2. Sentence Structure

- **Sentence length.** Mix lengths. Three consecutive sentences of similar length need breaking.
- **Rhythm.** Vary paragraph length, tone, and sentence endings. Uniform texture reads as generated.

## 3. AI Slop Elimination

Cut the empty patterns LLMs mass-produce in English.

### 3-1. Phrases to Avoid

These add no argument. They perform "I am writing carefully" without carrying a claim.

- **Throat-clearing openers**: "Here's what/why/this/that [X]", "The uncomfortable truth is", "The real [X] is", "Let me be clear", "The truth is,", "I'm going to be honest", "Can we talk about", "Here's the problem though". Any "here's what/this/that" construction is runway before the point; state the point.
- **Emphasis crutches**: "Full stop.", "Period.", "Let that sink in.", "Make no mistake". If the prior sentence carries the weight, the crutch is redundant; if it does not, the crutch cannot save it.
- **Meta-commentary**: "Hint:", "Plot twist:", "Spoiler:", "You already know this, but", "But that's another post", "X is a feature, not a bug", "The rest of this essay explains...", "In this section, we'll...", "As we'll see...", "I want to explore...". The text should move, not announce its own structure.
- **Performative emphasis and telling**: "creeps in", "I promise", "They exist, I promise" (false intimacy); "This is genuinely hard", "This is what leadership actually looks like" (announcing significance rather than demonstrating it).
- **Vague declaratives**: "The reasons are structural", "This is the deepest problem", "The stakes are high", "The consequences are real". If a sentence says something is important, deep, or structural without naming what, cut it or replace it with the specific thing.
- **Faux-insight setups**: "What nobody tells you", "The part everyone misses".
- **Fake-profound endings**: "The future isn't coming. It's already here."
- **Weasel attribution**: "experts agree", "studies show" without naming the source.
- **Business jargon**:

  | Avoid | Use instead |
  |---|---|
  | Lean into | Accept, embrace |
  | Landscape (context) | Situation, field |
  | Game-changer | Significant, important |
  | Double down | Commit, increase |
  | Take a step back | Reconsider |
  | Moving forward | Next, from now |
  | Circle back | Return to, revisit |
  | On the same page | Aligned, agreed |
  | Journey (process) | Process, path |
  | Foster | Encourage, support |
  | Unlock (potential) | Enable |
  | Streamline | Simplify |
  | Empower | Enable, let |

### 3-2. Filler Adverbs and Intensifiers

Do not scatter these. Adverbs that specify precision, sequence, or scope are not filler; keep them (approximately, previously, respectively, currently, partially, optionally, recursively, conditionally).

- **Filler adverbs**: literally, honestly, actually.
- **Empty intensifiers**: deeply, inherently, inevitably.
- **Announcement adverbs**: interestingly, importantly.
- **Filler phrases**: "In today's [X]", "At the end of the day", "When it comes to", "In a world where", "The reality is".

### 3-3. Metaphor Restraint

Do not borrow decorative metaphors for concepts that plain verbs already cover. "Journey" for a process, "landscape" for a field, "unlock" for enable, "harness" for use all dress up a common action in imported vocabulary. When the field has established a term as a term (architecture, layer, cache, pipeline), it is not a metaphor and stays. When in doubt, ask whether readers in the target field use a standard plain term; if yes, use it.

### 3-4. Structural Tells

- **Negative-listing runways** ("Not a framework... Not a methodology... A mindset."): collapse to the positive claim.
- **Thesis-statement headings.** Headings name a topic (noun phrase), not a conclusion ("X is Y").
- **Dramatic fragmentation**: "Simple. That's it." and standalone punchline paragraphs.

### 3-5. Intensity Vocabulary

- Reserve "might", "may", "could" for genuine uncertainty, counterfactuals, or reported states of mind.
- When lowering intensity, reach for mid-temperature assessments ("adequate", "uneven", "mixed") instead of maximum-temperature ones ("incredible", "essential", "game-changing").

## 4. Formatting and Punctuation

- One idea per paragraph; separate paragraphs with a blank line.
- Code, diffs, logs, and configuration fragments go in code blocks.
- Asides that leave the main line go in footnotes.
- Bold a term at its definition; use quotation marks for subsequent references.
- Do not stack two ideas into a heading with a separator; keep headings a single natural phrase.
- Do not end a heading with a period; headings are names, not sentences.
