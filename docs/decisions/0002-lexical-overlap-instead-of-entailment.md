# 0002 Lexical overlap and verbatim quotes instead of an entailment model

## Context

The gate must say whether a sentence is supported by the quote it cites. It is meant to run on a CPU in milliseconds with no API key, no network and no third-party package.

## Choice

Support is checked with rules (`gate.py`, checks 3, 4 and 6): the quote is verbatim in one doc sentence and at least 3 words; every number in the sentence sits in a cited quote by value; at least half of the claim's content words appear in the quote and at most one does not. Median check time is measured on every run by `evaluate.py`.

## Option turned down

A natural-language-inference or LLM judge for entailment. It would read meaning, including negation and units, but it adds a model dependency, a network or GPU cost, and a verdict that cannot be pinned by an exact test.

## Cost

Meaning is not checked. "Refunds are not allowed" citing a quote that says refunds are allowed passes when the words overlap, and "30 hours" for "30 days" passes when the number is in the quote. `tests/test_redteam.py::test_pin_negation_flip_is_not_detectable_and_is_documented` and `test_pin_unit_mismatch_is_not_detectable_and_is_documented` pin both as known holes. Faithful synonym rewordings are blocked: the paraphrase split shows 2 false positives out of 15.
