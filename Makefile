PYTHON ?= python3

.PHONY: test mutants regen

# what CI runs: the pytest suite, then the evaluator
test:
	$(PYTHON) -m pytest -q tests
	$(PYTHON) evaluate.py

# removes each defense in a scratch copy; exit 0 only if every mutant turns the suite red
mutants:
	$(PYTHON) mutants.py

# rewrites the generated README blocks from evaluate.py output
regen:
	$(PYTHON) evaluate.py --write-readme
