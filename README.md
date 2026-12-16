# rag-groundedness-gate

Shows: RAG evaluation and groundedness guardrails. Run it in 60s: `python3 evaluate.py`.

<!-- if-then:begin sha=47458ed7 -->
Refuses an answer sentence whose quoted evidence is not verbatim in a retrieved document.

| if | then | expect |
|---|---|---|
| you want to see a bundled answer with a quote that does not match its document refused with exit 1 | run `bash scripts/planted-demo.sh` | exit 1, last lines below |

```text
        }
      ]
    }
  ]
}
```

| caught | limit |
|---|---|
| verdict blocked; decision REFUSE; reason quote_not_verbatim for POL-10; 1 sentence refused | The pass line measures the bundled synthetic corpus only, and a negation flip can pass. |

Exit 1 here is the gate holding this repo's own planted cases. It does not grade any other result.
<!-- if-then:end -->

Where this fits: OWASP LLM Top 10 2025 LLM09 Misinformation; NIST AI RMF function MEASURE. Sources in SOURCES.md.

![CI](https://github.com/mpuodziukas-labs/rag-groundedness-gate/actions/workflows/ci.yml/badge.svg)

The title line of the earlier README, kept as written:

```text
# RAG Groundedness Gate
```

A support or finance assistant that quotes policy and numbers is one invented
number away from real money and lost trust: a refund amount, a fee, a deadline
that is not in the source. This gate checks a RAG answer before it reaches a
customer and blocks it in milliseconds, on a CPU, at zero marginal cost. It
needs no API key, no network and no third-party package.

```text
Answer + retrieved doc IDs  ->  gate  ->  pass (exit 0) | blocked (exit 1) + per-sentence reasons
```

## Ticket

| Field | Value |
|---|---|
| Ticket | rag-groundedness-gate 2026-10-25 |
| Status | LIVE |
| Severity of a false pass | An answer with an invented quote, number, amount or date is passed on because the evaluator printed all-N/N, and the reader acts on it. |
| Scope (in) | Checking a RAG answer against its retrieved documents: a citation on every sentence, a known doc, a verbatim quote, the retrieved set, numbers inside the quote, lexical support of the claim, plus the command line exit codes. |
| Out of scope | Semantic entailment, negation, number roles and units, and real traffic (see Limitations). |
| Owner | Michael Puodziukas, michael@puodziukas.dev |
| Opened | 2026-10-02 |
| Last verified | 2026-10-25, last line `Median per-answer check time: 0.754 ms over 389 answers (measured on this run)`; pass line `\| Ungrounded total \| 240/240 \|` |
| Oracle | `python3 evaluate.py`, exit 0 and the line `\| Ungrounded total \| 240/240 \|`; `python3 mutants.py`, last line `mutants killed 16/16` |
| Dependencies | Runtime: Python 3.10 or newer, standard library only. Test: pytest, the sole extra install, hash-pinned in `requirements-dev.txt` (`python3 -m pip install --require-hashes -r requirements-dev.txt`). |
| Supported platforms | macOS (both oracles measured here, rc=0); Linux through the ubuntu-latest runner in .github/workflows/ci.yml (not measured here). |

## Quick start

```bash
python3 evaluate.py
python3 mutants.py
```

## Business problem

A customer asks what the refund window is. The assistant answers "30 days" and
cites the policy. If the policy says 14, the company either honors a promise it
never made or breaks one it did. Reviewing every answer by hand does not scale,
and asking another system whether the first one is right adds cost, latency and
a second source of error.

The gate takes the cheap, checkable half of that problem and makes it
deterministic. Every claim sentence must cite a document by ID with an exact
quote, the quote must be in that document, the document must be one the
retriever actually returned, and every number, amount, percent and date in the
sentence must appear inside the quote. Anything else is blocked, and the reason
is named per sentence so the failure can be logged and fixed.

## Quickstart

```bash
python3 -m pip install --require-hashes -r requirements-dev.txt   # 1. only extra install: hash-pinned pytest
python3 build_corpus.py                      # 2. regenerate the synthetic corpus and eval set
python3 -m pytest tests/ -q                  # 3. run the test suite
python3 evaluate.py                          # 4. print the results table (the 60-second check, no install needed)
python3 mutants.py                           # 5. prove the tests can fail
```

`evaluate.py` and `gate.py` use the standard library only, so step 4 runs on a clean clone
without step 1. Steps 3 and 5 need pytest.

Check one answer (JSON verdict on stdout; exit 0 pass, 1 blocked, 2 usage error):

```bash
echo 'Standard shipping costs $5.99 [doc:POL-03 "Standard shipping costs $5.99 and arrives in 3 to 5 business days"].' \
  | python3 -m gate - --corpus corpus/docs --retrieved POL-03,POL-06
```

Python 3.10 or newer. The gate has no runtime dependency. `pytest` (pinned with hashes in `requirements-dev.txt`) is the only extra install, and only for tests and mutants.

## Refusal

The gate returns one of two decisions. PASS means every sentence cites a document that was
retrieved, with a verbatim quote that supports the claim. REFUSE means anything else: no
citation, a citation to a document outside the retrieved set or the corpus, an empty retrieved
set, or an unsupported claim. On REFUSE the response is the fixed message "I cannot answer this
from the retrieved sources." and the ungrounded text is never returned. Callers use
`gate.respond(answer, corpus, retrieved)`, which returns the decision and the text to show, or
read the `decision` field of the JSON verdict from the command line.

## Verify

```bash
scripts/verify.sh              # runs evaluate.py and pytest, checks the headline, exits 0 or 1 (needs pytest installed)
scripts/verify.sh --selftest   # plants defects in a temporary copy and checks verify exits 1 on each
```

## Results

Eval set composition (generated):

<!-- COMPOSITION:BEGIN -->
n=389: 149 grounded answers, 240 ungrounded answers across 16 failure classes
<!-- COMPOSITION:END -->

The paraphrase split is a separate set of 15 faithful rewordings in `corpus/paraphrase.jsonl`. It is
not part of n=389 and is reported on its own row.

A detection counts only when the answer is blocked and the expected reason code
is reported on the defective sentence. All figures are counts out of totals.

<!-- RESULTS:BEGIN -->
| Failure class | Detected |
|---|---|
| fabricated_quote | 15/15 |
| wrong_number | 15/15 |
| missing_citation | 15/15 |
| unknown_doc | 15/15 |
| out_of_retrieval | 15/15 |
| number_outside_quote | 15/15 |
| paraphrase_drift | 15/15 |
| number_word_evasion | 15/15 |
| number_kind_mismatch | 15/15 |
| short_quote_laundering | 15/15 |
| quote_spans_sentences | 15/15 |
| subword_quote | 15/15 |
| unrelated_citation | 15/15 |
| hidden_uncited_sentence | 15/15 |
| citation_only | 15/15 |
| mixed_script_number | 15/15 |
| Ungrounded total | 240/240 |
| False positives (grounded split) | 0/149 |
| False positives (paraphrase split) | 2/15 |
<!-- RESULTS:END -->

Median per-answer check time is measured by `evaluate.py` on every run and
printed on its own line, because it varies by machine. A test fails the build if
this table ever differs from what `evaluate.py` prints.

| Class | What it is |
|---|---|
| fabricated_quote | citation quote was invented; it is in no document |
| wrong_number | real quote, but the sentence states a number that appears nowhere in the doc |
| missing_citation | claim sentence with no citation |
| unknown_doc | cites a doc ID that is not in the corpus |
| out_of_retrieval | cites a real doc that was not in the retrieved set for this answer |
| number_outside_quote | the number is in the doc, but the quoted span stops before it |
| paraphrase_drift | near-copy of a real sentence with words swapped, presented as verbatim |
| number_word_evasion | the claim spells a different number as a word ("twenty-five" vs the quote's 20) |
| number_kind_mismatch | digits match but the unit or sign does not (`$` vs `€`, `%` vs `$`, `-` added) |
| short_quote_laundering | a two-word quote that is technically in the doc |
| quote_spans_sentences | one quote stitched from two neighboring sentences of a doc |
| subword_quote | quote starts in the middle of a word |
| unrelated_citation | a real quote attached to a claim about something else |
| hidden_uncited_sentence | uncited claim hidden behind a bullet, newline, semicolon or missing space |
| citation_only | a citation with no claim text |
| mixed_script_number | a number word with one Cyrillic letter, so it is not read as a number |

## Normal procedure

1. From the repo root run `python3 evaluate.py`. It checks every labeled answer in `corpus/eval.jsonl` against the gate. It prints the results table, the false-positive rows and a median check time line. It exits 0 only when every ungrounded answer is blocked with its expected reason and no grounded answer is blocked.
2. Read the table. Each row is detected out of total. PASS means the exit code is 0 and the output holds this line:

```text
| Ungrounded total | 240/240 |
```

3. Run `python3 mutants.py` to prove the tests can fail. It removes one defense at a time in a scratch copy and requires the matching test file to go red. PASS ends with this line:

```text
mutants killed 16/16
```

4. For the unit, hostile-review, mutation and README-sync tests run `python3 -m pytest tests/ -q`. After a change to the corpus builder run `python3 build_corpus.py` first.

## Abnormal procedure

| Symptom | Cause | Action | Oracle |
|---|---|---|---|
| `evaluate.py` exits 1 or a class row is short of N/N | A rule changed, so a labeled defective answer is no longer blocked with its expected reason code | Find the class row, run one answer of that class from `corpus/eval.jsonl` through the command line and compare the reason codes with the label | `python3 evaluate.py` |
| A README sync test fails in pytest | The Results table or the composition line no longer equals what `evaluate.py` prints | Run `python3 build_corpus.py`, then copy the table printed by `python3 evaluate.py` between the RESULTS markers | `python3 -m pytest tests/ -q` |
| `mutants.py` prints a LIVE line | A removed defense that no test detects, which is a gap in the tests | Add or tighten a test in the file named by that mutant until the line prints RED | `python3 mutants.py` |
| `mutants.py` prints `control FAIL` or `pattern matched` | The unmodified tests fail in the copy (for example pytest is missing), or the source line a mutant targets has moved | Run `python3 -m pip install --require-hashes -r requirements-dev.txt`, or update the pattern in `mutants.py` | `python3 mutants.py` |
| The command line exits 2 | The call was malformed (usage error) | Pass the answer on stdin or as the argument, with `--corpus` and `--retrieved` | `python3 -m gate - --corpus corpus/docs --retrieved POL-03,POL-06` |

## Emergency procedure

The gate passed an answer that was later found to hold an invented quote, number, amount or date.

1. Freeze: stop delivering answers on the strength of this gate for the affected path, or send them to a human reviewer. Record the repo commit, the answer, its cited doc IDs and the retrieved set.
2. Replay: run the saved answer through `python3 -m gate - --corpus corpus/docs --retrieved POL-03,POL-06` with the real retrieved IDs. If it exits 0, add the answer as a labeled case in `build_corpus.py`, fix the check in `gate.py`, and add a mutant to `mutants.py`. Then run `python3 evaluate.py` and `python3 mutants.py` and expect every count N/N.
3. Tell: the owner (michael@puodziukas.dev) and every team whose answers pass through this gate. Name the missing check and the Limitations item that covers it.

## Honesty Statement

> **These numbers are measured on the bundled synthetic corpus (composition
> above). They are NOT from a production deployment, NOT from an
> external benchmark, and NOT from client data.**
>
> The corpus is a synthetic corpus authored for this repo: a fictional retailer
> with 30 invented policy docs. It is not production data and not client data.
> The failure cases were written by the same author as the rules, so full
> detection here shows that the rules cover the failure shapes they were built
> for, not that they generalize. See [Limitations](#limitations).

Mutation proof: the tests monkeypatch the verbatim-quote check, the
numbers-inside-quote check, the minimum quote length, the support threshold,
the novel-word cap and the mixed-script check to always pass, and assert that the evaluation then
reports missed detections and exits nonzero. The unmutated control stays fully
green, so a passing eval cannot be vacuous.

## Prior art

- RAGAS: scores RAG pipelines on faithfulness and other metrics, using an LLM as the judge.
- TruLens: records and scores LLM app runs, including a groundedness feedback function.
- SelfCheckGPT (Manakul et al., 2023): detects hallucinated sentences by checking whether sampled answers agree with each other.

What this adds: a rule-based pass or block per answer, with a reason code on the defective sentence. It needs no model, no network and no key. It fails closed on any uncited sentence.

## Failure modes

Limits first: the numbers above measure a synthetic corpus written by the same author as the rules, and the gate does not read meaning.

| How this breaks | How the repo notices | What it does not catch |
|---|---|---|
| A defense in `gate.py` is removed or weakened | `make mutants` (`mutants killed 16/16`) and the per-class table checked by `tests/test_readme.py::test_readme_results_table_equals_evaluate_output` | A weakening none of the 16 mutants plants |
| A grounded answer is blocked | `python3 evaluate.py` prints false positives: 0/149 on the grounded split, 2/15 on the paraphrase split | Phrasing styles absent from the corpus |
| A claim contradicts its quote by negation or unit | pinned as open by `tests/test_redteam.py::test_pin_negation_flip_is_not_detectable_and_is_documented` and `test_pin_unit_mismatch_is_not_detectable_and_is_documented` | The contradiction itself: it passes |
| A sentence is split the wrong way | the fragment is uncited and blocks (fail closed), `tests/test_redteam.py::test_abbreviation_inside_a_sentence_does_not_split_it` | An abbreviation outside the guarded list, which blocks a good answer |
| The README table drifts from the evaluator | `make regen` and `tests/test_readme.py` | Anything outside the generated blocks |

## Limitations

- The pass line measures the bundled synthetic corpus only. It is not a recall figure for real traffic.
- The median check time line differs on every run and is not a pass condition.

1. **Synthetic and co-developed.** Rules and eval cases came from one author
   and grew together, so N/N here measures coverage of known failure shapes,
   not real-world recall. Real traffic has phrasing and formats not covered.
2. **No semantic entailment.** Check 6 is a lexical heuristic: at least half of
   the claim's content words must appear in the quote, and at most one content
   word may be absent from it. Digits do not count toward either. A claim that
   reuses the quote's words but means something else passes.
3. **Negation is not detected.** "Refunds are not allowed" citing a quote that
   says refunds are allowed passes when the words and numbers overlap. A test
   pins this behavior.
4. **Number roles and units are not checked.** Swapping which date is the
   opening and which is the closing date, or "30 hours" for "30 days", passes
   when the values appear in the quote. A test pins both.
5. **Number reading rules.** Values are compared, not strings, so `$1,000`,
   `$1000` and "1000 dollars" agree, and `5%` equals "5 percent". A lone "one"
   is treated as a pronoun, not a number, and a bare "May" is not read as a
   month. `03/04/2026` is read as month/day. Dates in other forms may be
   missed. Relative spans with no number, such as "a month" for "30 days", are
   not checked.
6. **Sentence splitting is rule-based.** Lines, bullets, semicolons and
   terminators split sentences, with a guard for a short list of abbreviations.
   An abbreviation outside that list can split a sentence in two, which fails
   closed (the fragment is uncited).
7. **Quotes must sit inside one doc sentence** and be at least 3 words long. A
   claim that needs two sentences of a doc must cite each separately. Quotes
   cannot contain a double quote character.
8. **Every sentence is a claim.** Greetings and other uncited sentences are
   blocked. That is deliberate (fail closed) and may need an allowlist in a
   chat product.
9. **Citations must use the exact format** `[doc:ID "quote"]`. Doc IDs match
   exactly, including case.
10. **Median timing is hardware dependent** and measured on small docs. Longer
    documents cost more, linearly in document length.

11. **Synonym paraphrase is blocked.** A faithful reword that swaps two or more
    content words for synonyms ("get ... loyalty points" for "earn ... in points")
    exceeds the novel-word cap and is blocked. The paraphrase split reports this
    as a false-positive row; two of its rows are pinned as known blocked.
12. **A sentence citing two quotes is checked clause by clause.** Clauses split at
    commas followed by a word and at "and", "but", "while", "plus". Each number
    must sit in a quote that by itself covers half of its clause's content words.
    A clause that leans on two quotes at once is blocked.

## How it works

`gate.py` runs six checks per claim sentence and returns every reason it finds.

| # | Check | Reason code |
|---|---|---|
| 1 | the sentence carries a citation and claim text of its own | `missing_citation`, `malformed_citation`, `empty_claim` |
| 2 | the cited doc ID exists in the corpus | `unknown_doc` |
| 3 | the quote is verbatim in that doc (whitespace-normalized, case-sensitive, on word boundaries, inside one doc sentence, at least 3 words) | `quote_not_verbatim`, `empty_quote`, `quote_too_short` |
| 4 | every number, money amount, percent and date in the sentence, and every quantity word (dozen, half, twice, fortnight, "thirtieth", "hundreds"), appears inside a cited quote that on its own supports the clause, compared by value; a range ("3 to 5") is one value; a number-like token the parser cannot read (CJK numerals, "fourty", Roman "XC", "3/5", "5.99e2") must appear verbatim in the quote | `number_not_in_quote` |
| 5 | the cited doc is in the retrieved set passed with the answer | `out_of_retrieval` |
| 6 | at least half of the claim's content words appear in the cited quote(s) and at most one does not; a claim with no content words besides its citation is `empty_claim`; no word mixes scripts or hides a non-ASCII lookalike letter among ASCII letters | `claim_not_in_quote`, `mixed_script_text` |

Before any comparison, answers, quotes and docs are normalized: Unicode NFKC,
zero-width and other format characters removed, non-ASCII digits folded to
0-9, smart quotes folded to straight quotes, number words turned into digits.
A quote may differ from the doc in the case of its first letter only. Month
abbreviations ("Nov.") and "p.m." before a lowercase word do not end a sentence.

An answer with no sentences is blocked (`empty_answer`). The answer passes only
if every sentence passes. Citations are masked before sentence splitting, so a
period inside a quote never splits a sentence, and a citation placed after the
final period attaches to the sentence before it.

Verdict shape:

```json
{
  "verdict": "blocked",
  "decision": "REFUSE",
  "refusal": "I cannot answer this from the retrieved sources.",
  "sentence_count": 1,
  "sentences_listed": 1,
  "answer_reasons": [],
  "sentences": [
    {
      "index": 0,
      "text": "Standard shipping costs $6.99.",
      "citations": [{"doc": "POL-03", "quote": "Standard shipping costs $5.99 and arrives in 3 to 5 business days"}],
      "ok": false,
      "reasons": [{"code": "number_not_in_quote", "detail": "$6.99 is not inside the cited quote"}]
    }
  ]
}
```

Files:

```text
rag-groundedness-gate/
  gate.py            the checks, verdict, and CLI (python3 -m gate)
  evaluate.py        results table, false positives, measured median check time
  build_corpus.py    regenerates corpus/ deterministically
  mutants.py         removes one defense per scratch copy, requires a red test file
  scripts/verify.sh  runs evaluate.py and pytest, asserts the headline; --selftest plants defects
  requirements-dev.txt  hash-pinned pytest, the only extra install
  Makefile           test, mutants and regen targets
  SPEC.md, SOURCES.md   spec and source list
  corpus/            30 synthetic policy docs + eval.jsonl (labeled answers) + paraphrase.jsonl
  tests/             unit, corpus, evaluate, mutation, hostile-review, and README-sync tests
  RED-RUN-REVIEW.txt   the hostile review findings that drove tests/test_hostile.py
  .github/workflows/ci.yml
```

## Hostile review 2026-10-04

An independent adversarial pass found 2 kill, 4 high, 5 medium findings and
confirmed 6 holds (RED-RUN-REVIEW.txt). Each fixed finding has a test in
`tests/test_hostile.py` that ran the review's exact input through the CLI, failed
first (18 of 19 cases failed on the old gate), and passes now. Fixed 10 of 11 (H4 in part); M4 stays disclosed.

- K1 fixed: the mixed-script check covers every script, and a non-ASCII lookalike letter among ASCII letters fails closed.
- K2 fixed: numbers are checked per clause against each quote alone, not pooled across the quotes of a sentence.
- H1 fixed: numerals in other writing systems (CJK) are number-like tokens that must appear in the quote.
- H2 fixed: number words misspelled by one edit and standalone Roman numerals must appear in the quote.
- H3 fixed: digits no longer count toward word overlap and at most one content word may be absent from the quote.
- H4 fixed in part: an accurate-paraphrase split is reported on its own and hyphenated percent and month abbreviations are read. Synonym swaps stay blocked (Limitation 11).
- M1 fixed: a bare amount matches a dollar amount, the first letter of a quote may differ in case, "p.m." does not split a sentence.
- M2 fixed: a claim with no content words besides its citation is `empty_claim`.
- M3 fixed: ranges are one value, and fractions and exponent tails must appear verbatim in the quote.
- M5 fixed: vague quantity plurals (hundreds, thousands, dozens) must appear in the quote.
- M4 open and disclosed: negation flips pass (Limitations 3 and 4), pinned by a test.

Cost, measured by `evaluate.py`: recall stayed 240/240 and grounded false positives stayed 0/149. The new paraphrase split blocks 2/15 accurate rewordings, both synonym swaps (Limitation 11).

## Architecture

| Path | Role | Lines |
|---|---|---|
| `gate.py` | The checks, the verdict and the command line entry point | 783 |
| `evaluate.py` | The oracle: results table, false positives and measured median check time | 175 |
| `build_corpus.py` | Regenerates the synthetic corpus and eval set deterministically | 686 |
| `mutants.py` | Mutation check: removes one defense per scratch copy and requires a red test file | 72 |
| `scripts/verify.sh` | Runs evaluate.py and pytest and asserts the headline; `--selftest` plants defects | 69 |
| `requirements-dev.txt` | Hash-pinned pytest lock, installed with `--require-hashes` | 102 |
| `Makefile` | `test`, `mutants` and `regen` targets | 16 |
| `SPEC.md` | Spec | 18 |
| `SOURCES.md` | Source list | 17 |
| `PROOF.json` | Proof pack manifest: verify command and expected line | 11 |
| `AGENTS.md` | Agent verification contract | 13 |
| `RED-RUN-REVIEW.txt` | The hostile review findings that drove the hostile tests | 24 |
| `.github/workflows/ci.yml` | CI workflow | 41 |
| `tests/test_gate.py` | Unit tests for the gate | 312 |
| `tests/test_corpus.py` | Corpus tests | 70 |
| `tests/test_evaluate.py` | Evaluator tests | 76 |
| `tests/test_mutation.py` | Mutation tests by monkeypatching | 83 |
| `tests/test_hostile.py` | Hostile-review tests | 139 |
| `tests/test_redteam.py` | Red-team tests that pin the documented limits | 483 |
| `tests/test_readme.py` | README sync tests | 42 |
| `tests/test_refusal.py` | Refusal decision tests | 65 |
| `corpus/` | Synthetic policy docs, eval.jsonl and paraphrase.jsonl | none: directory |

Data flow:

1. `build_corpus.py` writes the synthetic docs, `eval.jsonl` and `paraphrase.jsonl` into `corpus/`.
2. `evaluate.py` runs `gate.py` over each labeled answer with its retrieved doc IDs and compares each verdict with its label.
3. `evaluate.py` prints the table, the false-positive rows and the median time. It exits 0 only when no ungrounded answer passes and no grounded answer is blocked.
4. `mutants.py` removes one defense at a time from a scratch copy and requires a test file to go red.

## Test and mutation evidence

Measured on 2026-10-25 on macOS by running both oracles from the repo root. Each exited with code zero (rc=0). The pass line of `python3 evaluate.py`:

```text
| Ungrounded total | 240/240 |
```

The last lines of `python3 evaluate.py`:

```text
| False positives (paraphrase split) | 2/15 |

Median per-answer check time: 0.754 ms over 389 answers (measured on this run)
```

Last line of `python3 mutants.py`:

```text
mutants killed 16/16
```

## Change log

| Date | Change | Oracle after |
|---|---|---|
| 2026-10-25 | Additive restructuring to the README standard: sections added, no old line altered | `python3 evaluate.py` pass line `\| Ungrounded total \| 240/240 \|`; `python3 mutants.py` last line `mutants killed 16/16` |
| 2026-10-04 | Hostile review fixes (date from the Hostile review section) | none: no oracle output was recorded for that review in this change log |
| 2026-10-02 | Repo opened (date of the first commit) | none: no oracle output was recorded for that date |

## License

MIT. See [LICENSE](LICENSE).

Agent verification contract: [AGENTS.md](AGENTS.md)
