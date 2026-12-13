# Spec

Goal: a groundedness gate that checks each sentence of a RAG answer against its source documents and blocks answers that carry an unsupported claim, with detection counts measured on a synthetic eval set.

Inputs: the source documents under `corpus/docs`; the eval set in `corpus/eval.jsonl`; the accurate-paraphrase split in `corpus/paraphrase.jsonl`.

Outputs: a pass or block verdict with reason codes on the defective sentence; the evaluator table of N/N counts per failure class; an exit code (0 pass, 1 block or miss, 2 usage error).

Success: `make test` exits 0 (pytest green, every defect detected, no false positive on the grounded split) and `make mutants` exits 0 (every removed defense turns the suite red).

Limits: semantic entailment, negation, number roles and units, and real traffic are out of scope. See the README Limitations section.

| step | command | what it proves |
|---|---|---|
| results table | `python3 evaluate.py` | every failure class is detected and the grounded answers pass |
| test suite | `make test` | the suite and the evaluator pass on the working tree and in a fresh clone |
| mutation pass | `make mutants` | each removed defense turns its tests red, exit 0 only when all are killed |
| readme sync | `make regen` | the generated README blocks equal the evaluate.py output, a clean clone stays clean |
