---
title: A selector that ends in a choice of names is asked of every element
area: frontend
date: 2026-12-21
problem_type: performance
component: app/frontend/pro/look
tags: [css, selectors, is, has, frame time, pseudo-element]
applies_when: A style sheet of the live page is written or tidied, or matching styles takes long while a piece plays.
---

## Problem

After the page had its new look, matching styles took nearly twice as long
while a piece played, with no animation, filter or shadow added. Nothing on the
page looked wrong, and no test failed.

A second fault came from the same tidying. The lines between the groups of the
live input kept their old colour: the new rule for them was a list of `::before`
and `::after` inside an `:is()`, and it matched nothing.

## Cause

The browser keeps its rules by the name their selectors end in, and asks of an
element only those kept under a name it has. `.x :is(.a, .b)` ends in no name,
so it is asked of every element there is. There were some 150 of them, and a
playing piece changes each segment of its meters many times a second.

A pseudo-element may not stand inside `:is()` or `:where()`. The browser drops
that part of the choice and keeps the rest, without a warning.

## Solution

The names are written out, `.x .a, .x .b`, in every sheet of
`app/frontend/pro/look/` and in `app/frontend/pro/tokens.css`. A choice in the
middle of a selector, or beside a name of its own (`.a:is(:hover, .b)`), costs
nothing of the kind and stays. A pseudo-element stands at the end, behind each
name.

## Prevention

`app/frontend/test/has-selectors.test.ts` fails a selector of those sheets that
ends in a choice of names. It also holds what a `:has()` may be asked of, which
costs a frame in another way. It does not look at `application.css` for the
first rule, and it does not find a pseudo-element inside a choice.
