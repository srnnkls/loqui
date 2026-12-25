---
description: Form of documents only agents read. Lint one reading path at a time, the skill with the guide of one language; languages repeat each other by design.
params:
  over-budget: {max-paragraph: 100}
  restated: {min-words: 5, similarity: 0.2}
data:
  max-page:
    .md: 600
    README.md: 1800
    guides/rust/README.md: 2500
    guides/rust/domain.md: 1200
  recap-titles: [summary, recap, takeaways, checklist, review prompts, review questions]
  pointer-titles: [related, see also, further reading, references, sources, primary sources, supporting documentation]
  rule-words: [read, run, put, ask, use, prefer, avoid, never, must, should, do not, keep, choose, make, write, group, treat, only, nothing]
---

# Agent docs

## recap-section

A section titled as a recap, checklist or review repeats the rules of its page. Move a rule only the recap states to its topic, then delete the section.

```sq
(rule recap-section
  :message "\"{@s.title}\" repeats the page; move what only it says to its topic and delete it"
  (row :table recap-titles :value ?title)
  (section :title (contains ?title)) @s)
```

### Matches

```md
# Errors

Raise exceptions by default.

## Summary

- Raise exceptions by default.
```

```md
## Quick Anti-Patterns Checklist

- Mutable default arguments
```

### Passes

```md
# Errors

Raise exceptions by default.
```

## pointer-list

A closing list of links names no moment to read them. Link from the rule that needs the page; a README's topic table says when to read each.

```sq
(rule pointer-list
  :message "\"{@s.title}\" lists links apart from the rules that need them"
  (row :table pointer-titles :value ?title)
  (section > (heading :norm ?title) (item) (not (section))) @s)

(rule pointer-list
  :message "links apart from the rules that need them"
  (paragraph :prose /^(?:Related|See also)\b[^:]*:/ (link)) @p)
```

### Matches

```md
## Related

- [errors](errors.md): conditions
```

```md
Related guidance: [errors](errors.md) and [tests](test.md).
```

### Passes

```md
## Cancel

Return a retryable error, see [errors](errors.md#retry).
```

```md
## Topics

| Read | Before |
|---|---|
| [errors](errors.md) | returning or catching an error |
```

```md
## Resources

- `git.operations.rebase`: rebase strategy
```

## idle-lead

The paragraph under the title states no rule, by the words of `rule-words`. Open with the rule that holds for the whole page, or with none.

```sq
(define (states-rule ?p)
  (row :table rule-words :value ?word)
  (paragraph :node ?p (sentence :prose (word ?word))))
(define (states-rule ?p)
  (paragraph :node ?p :prose /:$/))

(rule idle-lead
  :message "the page opens without a rule"
  (section :level 1 > (heading) . (paragraph :node ?p) @p)
  (not (states-rule ?p)))
```

### Matches

```md
# Errors

Error handling, exception hierarchies and error propagation.
```

### Passes

```md
# Errors

Use a return value where callers branch on the result.
```

```md
# Errors

## Raise

Raise exceptions by default.
```

## about-the-page

A sentence on the page itself, or on when it was checked and against what, changes nothing the agent writes.

```sq
(rule about-the-page
  :message "speaks about the page, not the code"
  (sentence :prose #"(?i)^(?:this|the|these) (?:guides?|chapter|page|catalog|guidance|document)\b|\bin this guide\b|\bchecked (?:against|with)\b|\b20\d\d-\d\d-\d\d\b|\b\d{1,2} (?:january|february|march|april|may|june|july|august|september|october|november|december) 20\d\d\b") @s)
```

### Matches

```md
This guide targets Rust 1.98.1.
```

```md
Examples target Go 1.27 and were checked with Go 1.27.1.
```

```md
As of 14 September 2026, `simd` is experimental.
```

### Passes

```md
Target Go 1.27.
```

## over-budget

Prose words of a page and of a paragraph; code spans, code blocks and links' destinations are left out. `max-page` maps a part of a page's path to its limit; the largest that matches holds.

```sq
(rule over-budget
  :message "{?n} words of prose on the page; at most {@max}"
  (row :table max-page :key ?part :value ?max)
  (file :path (contains ?part) :prosewords ?n) @f
  (group @f ?n (max ?max @max (< ?n))))

(rule over-budget
  :message "{@n} words in the paragraph; at most {$max-paragraph}"
  (paragraph :prosewords (> $max-paragraph) @n) @p)
```

### Matches

```md max-page..md=3
Raise exceptions by default.
```

```md max-paragraph=3
Raise exceptions by default.
```

### Passes

```md
## Errors

Raise exceptions by default.
```

```md max-page..md=3 max-page.example.md=5
Raise exceptions by default.
```

## restated

A paragraph that repeats an earlier one in other words, by its prose. Unlike std's `similar-content` it leaves out markup, code spans and paragraphs with a link, whose shared destinations read as shared phrases.

```sq
(rule restated
  :message "restates {@original}, {@score.percent} of the phrases"
  :at @copy :related @original
  (paragraph :node ?n :prose ?text :prosewords (>= $min-words) (not (link))) @original
  (paragraph :node (after ?n) :prose (near ?text $similarity @s) :prosewords (>= $min-words) (not (link))) @copy
  (group @copy (max @s @score)))
```

### Matches

```md
Catch errors at application boundaries.

- **DO** catch errors at application boundaries
```

### Passes

```md
Catch errors at application boundaries.

- Propagate errors through core logic
```
