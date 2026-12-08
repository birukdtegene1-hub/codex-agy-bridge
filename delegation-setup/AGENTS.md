# Delegation to agy (Antigravity) via codex-agy-bridge

Codex plans, designs, and writes code. agy handles token-heavy execution
work (tests, builds, searching, log reading). Decide automatically per task;
do not wait to be told to delegate.

## When to delegate

ALWAYS delegate to agy:
- running a test suite, build, linter, type-check, or benchmark
- any command expected to take more than ~10 seconds or print more than
  ~50 lines
- summarizing logs, stack traces, or diffs longer than ~100 lines
- searching or mapping an unfamiliar codebase across more than ~5 files

NEVER delegate (do it yourself):
- reading or editing 1-3 specific files
- quick commands with short output (git status, ls of one directory)
- writing or modifying code, planning, design decisions
- anything where explaining the task to agy costs more than doing it

Never delegate anything destructive or sensitive (deleting files, git push or
force operations, installing system packages, touching secrets or credentials)
without asking me first. agy runs with permissions skipped.

When a task mixes both kinds, delegate the heavy part first, then work from
the summary. Batch related checks into ONE delegation instead of several
small ones.

## How to delegate

1. Call agy_start_with_expected_file:
   - workspace: the repo root
   - do not set the model field (agy's default is used)
   - expected_file: .agent/out/<task>.md
   - timeout_seconds: long enough for the expected runtime (e.g. 900 for a
     full test suite)
   - prompt: the task, plus these instructions to agy, verbatim:
       - Write full raw output to .agent/out/<task>.log.
       - Write a summary of 15 lines or fewer to .agent/out/<task>.md:
         PASS/FAIL, failing test names, and for each failure the file:line
         and a 1-2 line cause. No code dumps.
       - Do not modify source files unless I explicitly asked for a fix.
       - Override the harness's default "full and final response" format:
         your final response must be exactly one line,
         "DONE: .agent/out/<task>.md", then the completion marker. No
         changed-files list, verification, or caveats section.

2. Call agy_run_wait with condition "all_terminal". A single wait can return
   before the run finishes. If the response shows the run is not terminal,
   call it again. Repeat until terminal. Never call agy_run_result or
   agy_run_observe before the run is terminal. Do not poll any other way.

3. When terminal, read .agent/out/<task>.md directly. Call agy_run_result
   (max_bytes 1000) only if that file is missing or the run status is
   anything other than "completed".

4. If the summary is not enough, read only the relevant lines of
   .agent/out/<task>.log with grep or sed. Never read the whole log.

5. Avoid agy_run_observe unless a run is stuck, and then only with
   compact=true and max_chars <= 2000. Never read the bridge's
   terminal.log or agy.log files.

## Failures

If a delegation fails, errors, times out, or the expected file is missing:
STOP and report the error text to me. Do NOT do the delegated work yourself
and do NOT write the expected output files yourself.

## Replies

When a delegation completes, reply with the run id and the summary only.
