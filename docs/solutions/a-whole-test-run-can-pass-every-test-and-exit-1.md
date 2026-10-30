---
title: A whole test run can pass every test and exit 1
area: frontend-tests
date: 2026-10-15
problem_type: gotcha
component: app/frontend/test/factory-browser.test.tsx
tags: [vitest, jsdom, event-loop, timeout, exit-code]
applies_when: "`npm test` ends with \"Timeout calling onTaskUpdate\" and no failed test."
---

## Problem

The whole `npm test` ended with an error that belonged to no test:
"Timeout calling onTaskUpdate". Every test had passed.

## Cause

`app/frontend/test/factory-browser.test.tsx` is a long file of component
tests. Most of them draw and read with no wait, so the file ran as one turn
of the event loop, about a minute on a busy machine. In that turn the test
runner's own messages went unread, and the worker's call back to the runner
timed out.

The comment in the file's `afterEach` says this much. Two things beside it
were read in the Vitest installed here (3.2.7) and are not written in the
repository. A call from the worker waits 60 seconds unless it is given
another limit. An error outside any test sets the run's exit code to 1 unless
`dangerouslyIgnoreUnhandledErrors` is set, and `vitest.config.ts` does not set
it.

`testTimeout` in `vitest.config.ts` is 30 seconds for each test. It does not
catch this. No one test is slow.

## Solution

The file's `afterEach` waits one turn of the loop after each test:

```ts
afterEach(async () => {
  cleanup()
  // ...
  await new Promise((resolve) => setTimeout(resolve, 0))
})
```

The runner's messages get through between tests.

## Prevention

- A test file that runs long with no real wait gives the loop a turn after
  each test, as this one does. No test here enforces it.
- Judge a whole run by its exit code, not by its count of passed tests. Read
  the end of the output for an error that names no test.
