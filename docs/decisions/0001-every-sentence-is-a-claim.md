# 0001 Every sentence is a claim and an uncited one blocks the answer

## Context

The gate sits between a RAG answer and a customer. It has to decide, per answer, pass or blocked. Answers mix claims with filler such as greetings.

## Choice

Every sentence must carry a citation with claim text of its own. The answer passes only if every sentence passes (`gate.py`, check 1). An answer with no sentences is blocked as `empty_answer`. Citations are masked before sentence splitting, so a period inside a quote never splits a sentence. A sentence split the wrong way fails closed: the fragment is uncited and blocks.

## Option turned down

Check only sentences that look like claims (a number, a currency symbol, a policy word) and let the rest through. A claim written without those cues would pass. The `hidden_uncited_sentence` class (an uncited claim behind a bullet, newline, semicolon or missing space) is in the eval set because that shape is the obvious attack on this option.

## Cost

Greetings and other harmless uncited sentences are blocked. The README names this under Limitations item 8 and says a chat product may need an allowlist. A rare abbreviation outside the guarded list can split a sentence and block a good answer. `tests/test_gate.py::test_one_uncited_sentence_blocks_whole_answer`, `test_empty_answer_is_blocked_not_passed` and `tests/test_redteam.py::test_uncited_claim_hidden_by_splitting_is_blocked` pin the rule.
