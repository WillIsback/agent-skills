# Learning-mode hands-on exercises

An exercise lasts **at most 15 minutes**, is done in `exercices/` (not versioned) and has
an **observable success criterion**. William does it himself; the agent gives the
instructions, answers questions and checks the result. Pick the one that hits exactly
the concept not mastered; invent one in the same format if none fits.

| Domain | Exercise | Success criterion |
|---|---|---|
| Tests | Deliberately break one line of the tested code, run the suite, explain which test fails and why. | William predicts the failing test **before** running, then explains it. |
| Tests | Write a test for an uncovered edge case (missing value, out of range, wrong type). | The test fails on a faulty version and passes on the right one. |
| Coverage | Read the coverage report and point out the riskiest uncovered line. | Choice argued by the impact of an error on that line. |
| API and validation | Write a validation rule (Pydantic schema, bounds) and try it with `curl` on one valid and two invalid inputs. | Expected HTTP codes and messages obtained and explained. |
| API | Measure the latency of 50 requests with and without loading the model on each call. | Gap measured and explained. |
| Docker | Build the image by hand, then remove a `COPY` line and observe the failure. | William explains what each instruction brings and why the image ships only what is needed. |
| CI/CD | Read a GitHub Actions run and trace the order of jobs and their dependencies (`needs`). | Correct diagram of the test → build → deployment order. |
| CI/CD | Introduce a lint error on a branch and predict which job blocks. | Correct prediction and explanation of branch protection's role. |
| Data and drift | Interpret a drift chart or report (Evidently or equivalent) on one feature. | Tell apart population change, collection problem and real degradation; propose an action. |
| Data | Compute by hand a PSI or a test statistic on two small samples. | Value consistent with the tool and correct reading of the threshold. |
| Performance | Profile a function (`cProfile`), find the bottleneck. | Bottleneck named with the number that proves it. |
| Performance | Compare inference time before and after an optimization (ONNX, batching). | Gain measured, and check that predictions are identical or within a defined tolerance. |
| ML | Change the decision threshold and observe the effect on business cost. | William links threshold, false positives, false negatives and cost. |
| Security | Find where a secret could leak (logs, image, repo) and check it does not. | Safe location justified (CI secret, environment variable). |
