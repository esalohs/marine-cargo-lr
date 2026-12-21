# Tuning iteration 0: baseline

## Scoring definition

> Quoted from `benchmark.py` docstring:

```
Scoring definition
------------------

Each fallback question (``run_benchmark``) is asked once, in its own Genie
conversation (``ws.genie.start_conversation_and_wait``), at most
``max_workers`` at a time; HTTP 429 and 5xx responses are retried with
exponential backoff (``_with_backoff``). Per result:

* **sql_generated**: the answer has a query attachment with non-empty SQL.
* **sql_succeeded**: SQL was generated and its query result
  (``ws.genie.get_message_attachment_query_result``) has statement state
  ``SUCCEEDED``.
* **matches_expected**: ``None`` when the question has no expectation, or has
  only ``expected_sql`` and no ``warehouse_id`` was given (not evaluated).
  Otherwise ``False`` unless the SQL succeeded and:

  * ``expected_answer`` is a scalar: some cell of the first result row equals
    it;
  * ``expected_answer`` is a list: the result rows equal the expected rows as a
    multiset (row order ignored; a scalar list item is a one-column row);
  * ``expected_sql`` (evaluated on ``warehouse_id``): the result rows equal the
    expected query's rows as a multiset.

  When both are given, ``expected_answer`` is used. Values are compared after
  normalization: numbers with relative tolerance 1e-4 (absolute 1e-6), other
  values as trimmed, case-insensitive strings, ``NULL`` as ``None``.
* **unit_mismatch**: the result is not a match, but would be if the expected
  ratio were multiplied by 100 or divided by 100 (a 0-1 ratio returned as a
  percentage, or the reverse). Ratio expectations are: a scalar of a
  ``type:ratio`` question or any non-integral scalar; for row expectations, the
  non-integral numeric cells. A unit mismatch still counts as a miss.
* **needs_review** (evaluation runs only): Genie could not grade the answer;
  it counts as not matched and is listed in ``EvalRun.needs_review``.

Summary counts: ``total``, ``sql_generated``, ``sql_succeeded``,
``with_expectations`` (results whose ``matches_expected`` is not ``None``),
``matches_expected``, ``errors``, ``unit_mismatch``, ``needs_review``.

**accuracy** = ``matches_expected / with_expectations`` when
``with_expectations > 0`` (``accuracy_basis = "expected"``), else
``sql_succeeded / total`` (``accuracy_basis = "succeeded"``); 0.0 for an empty
run. The tuning gate is ``accuracy >= 0.70`` (``ACCURACY_GATE``). Per split,
``Summary.tuning`` and ``Summary.holdout`` are ``{n, correct, accuracy}`` over
the results with expectations in that split (``accuracy`` 0.0 when ``n`` is 0).
```

| Metric | Value |
|---|---|
| Eval run | 01f1fce5bdd112feb31be4e93411d936 |
| Started | 2026-12-21T02:25:08Z |
| Tuning accuracy | 76.3% (87/114) |
| Holdout accuracy | 59.0% (23/39) |
| Next plan | /Workspace/Users/ethan.lee@databricks.com/.wtw-agentic-de/marine-cargo-lr/docs/tuning/tuning_plan_01.md |
| Asymptote reached | no |
| Stop rule | 0 tuning plan(s) applied; the stop rule needs at least 3 |
| Last deltas (pp) | [] |
| Holdout gap (pp) | 0.0 |

## Changes

_None._

## Tuning failures

Holdout failures are not listed.

| ID | Question | SQL succeeded | Unit mismatch | Needs review | Error |
|---|---|---|---|---|---|
