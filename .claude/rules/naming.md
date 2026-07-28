---
description: Naming standards for variables, classes, functions, and constants — applied to all source files
paths: ["**/*.ts", "**/*.tsx", "**/*.js", "**/*.jsx", "**/*.mjs", "**/*.cjs", "**/*.py", "**/*.go", "**/*.rs", "**/*.php", "**/*.java", "**/*.kt", "**/*.rb", "**/*.swift"]
---

# Naming Standards

A name is the most-read piece of documentation in the codebase. These rules are not
style preferences — poor names measurably slow comprehension and defect-finding, so
treat a bad name as a defect, not as a nitpick.

## Core Rule: The Name Answers the Question

Every name must answer *why it exists, what it does, and how it is used* without a
comment. **If a name needs a clarifying comment, the name is wrong — rename it and
delete the comment.**

```typescript
// Bad — needs a comment to be understood
const d = 30; // elapsed time in days

// Good — the name carries the meaning
const elapsedTimeInDays = 30;
```

## Casing by Construct

| Construct | TS / JS | Python | Go | Rust | PHP |
|-----------|---------|--------|-----|------|-----|
| Class / type / interface / enum | `UpperCamelCase` | `UpperCamelCase` | `UpperCamelCase` | `UpperCamelCase` | `UpperCamelCase` |
| Variable / parameter / property | `lowerCamelCase` | `snake_case` | `lowerCamelCase` | `snake_case` | `lowerCamelCase` |
| Function / method | `lowerCamelCase` | `snake_case` | `lowerCamelCase` | `snake_case` | `lowerCamelCase` |
| Constant (module-level, fixed) | `CONSTANT_CASE` | `CONSTANT_CASE` | `UpperCamelCase` | `CONSTANT_CASE` | `CONSTANT_CASE` |
| Enum member | `CONSTANT_CASE` | `CONSTANT_CASE` | `UpperCamelCase` | `UpperCamelCase` | `CONSTANT_CASE` |

Exported/public visibility in Go is expressed by the initial capital — that is the
language rule and it wins over the table above.

`CONSTANT_CASE` is only for values that are **deeply immutable and known at author
time**. A `const` binding to a mutable object or a value computed at runtime is a
variable: `const activeUsers = await loadUsers()` is `lowerCamelCase`, not
`ACTIVE_USERS`.

## Variables

- **Nouns or noun phrases.** A variable holds a thing; it does not perform an action.
- **Booleans read as an assertion**: prefix with `is`, `has`, `should`, `can`, or `did` —
  `isActive`, `hasPendingInvoice`, `canRetry`. Never name a boolean for its negative
  (`isNotReady`, `disableSync`) — double negatives break readers on every use.
- **Collections are plural**: `users`, `orderIds`. A single item is singular: `user`.
- **Units and currency are part of the name**: `timeoutMs`, `payloadSizeBytes`,
  `priceInCents`, `distanceKm`. Unit-less numbers are how production incidents start.
- **No magic numbers or magic strings.** Extract to a named constant at the top of the
  module: `const MAX_LOGIN_ATTEMPTS = 5`.
- **No type encoding.** No Hungarian notation (`strName`, `arrItems`, `bIsReady`,
  `objUser`), no type suffixes (`userString`, `dataArray`). The type system already
  says this, and the name lies the moment the type changes.
- **No noise words.** `userData`, `userInfo`, `userObject`, and `theUser` all mean
  `user`. Drop the suffix.

## Name Length Scales With Scope

Short names are acceptable exactly where the reader can see the whole lifetime of the
variable at once:

- **Scope of ~10 lines or fewer** — short names are fine: loop indices `i`/`j`,
  a lambda parameter `u` in `users.map(u => u.id)`, a caught error `err`.
- **Function-wide scope** — full descriptive words.
- **Module, class field, or exported scope** — fully descriptive, unambiguous, and
  searchable. A name someone must `grep` for is worth every character it costs.

A single-letter name that outlives its screen is a rename, not a style choice.

## Classes

- **Nouns or noun phrases**: `Invoice`, `PaymentProcessor`, `UserRepository`.
  Never a verb (`ProcessPayment`) and never a sentence (`HandleUserLoginAndAudit`).
- **Singular**, unless the class genuinely models a collection (`InvoiceCollection`).
- **No `I` prefix on interfaces** (`IUserService`) and no `Impl` suffix
  (`UserServiceImpl`). Name the interface for the concept and the implementation for
  what makes it specific: `UserRepository` → `PostgresUserRepository`.
- **Banned grab-bag suffixes**: `Manager`, `Helper`, `Util`, `Utils`, `Data`, `Info`,
  `Processor`, `Handler`, `Service` *when it means nothing more than "some code"*.
  These names mean "I did not decide what this class is for", and the class becomes a
  dumping ground. If you cannot name the responsibility in one noun, the class has more
  than one responsibility — split it.
  - Legitimate exception: an established framework or architectural pattern already in
    use in this project (`AuthService` in a service-layer architecture, an Express
    `ErrorHandler`). Follow the surrounding code; do not introduce the pattern fresh.
- **Suffixes that carry real meaning are encouraged** because they state the pattern:
  `*Repository` (data access), `*Controller` (HTTP entry point), `*Factory` (constructs
  objects), `*Error` (throwable). Use them only when the class actually is that thing.
- **Class names come from the domain**, not from the implementation. Use the vocabulary
  in `docs/PRD.md` and `docs/architecture/ARCHITECTURE.md` — if the product calls it a
  "Booking", the class is `Booking`, not `ReservationRecord`.

## Functions and Methods

- **Verb phrases**: `calculateTotal`, `sendInvitation`, `parseConfig`.
- **Predicates read as questions**: `isEligible`, `hasAccess`, `shouldRetry` — and they
  return a boolean, nothing else.
- **The name matches the whole job.** A name containing "and" (`validateAndSave`) is
  telling you the function does two things — split it. A `get*` that also writes to the
  database is a lie; call it `fetchOrCreate*`.
- **Async functions that perform I/O say so**: `fetchUser` (network), `loadUser`
  (storage/cache), `getUser` (cheap, in-memory). Keep this distinction consistent —
  it is how a reader knows what is expensive.

## One Word Per Concept

Pick one term for each concept and use it across the entire codebase. `fetch`, `get`,
`retrieve`, and `load` used interchangeably for the same operation force the reader to
check whether the difference is meaningful. Same for `user` vs `account` vs `member` —
if they are the same thing, use one word; if they are different, the names must make the
difference obvious.

Use opposite pairs consistently: `begin`/`end`, `open`/`close`, `create`/`destroy`,
`add`/`remove`, `start`/`stop`, `first`/`last`, `min`/`max`, `next`/`previous`.

## Abbreviations and Acronyms

- **Allowed** — universally understood, no explanation needed: `id`, `url`, `uri`,
  `http`, `api`, `db`, `uuid`, `io`, `sql`, `html`, `css`, `json`, `xml`, `max`, `min`,
  `ms`, `env`, `config`, `req`, `res` (in HTTP handler signatures only).
- **Not allowed** — anything project-invented or ambiguous: `usr`, `crDt`, `pymtProc`,
  `tmp2`, `mgr`, `calc`, `val`, `obj`. Names must be pronounceable — you will say them
  out loud in review.
- **Acronyms are treated as words in camelCase**: `loadHttpUrl`, `parseXmlResponse`,
  `userId` — not `loadHTTPURL` or `userID`. Exception: platform-mandated identifiers
  (`XMLHttpRequest`) and Go, where `userID` and `HTTPClient` are the language convention.

## Names Must Not Be Disinformative

- Do not call something a `List` (or `Map`, `Queue`) unless it is that type.
- Do not reuse a name that means something specific elsewhere in the system for a
  different concept.
- Names must differ in more than one character or one word of noise:
  `getUserInfo` / `getUserData` / `getUserRecord` in the same module is a guarantee that
  someone calls the wrong one.

## Renaming Existing Code

- A rename is a **behaviour-preserving refactor**: commit it separately as
  `refactor(<scope>): rename X to Y`, never bundled into a feature commit — mixed diffs
  hide the real change from reviewers.
- Renaming a **public API, exported symbol, database column, or event name** is a
  breaking change. It needs a deprecation path (add the new name, migrate callers,
  remove the old one in a later change) — see `.claude/rules/migrations.md` for the
  database equivalent.
- Do not drive-by rename unrelated code inside a feature PR.

## Review Checklist

A reviewer blocks the change (🔴 REQUIRED) if any of these are true:

- [ ] A name needs a comment to be understood
- [ ] Hungarian notation, type suffixes, or `I`-prefixed interfaces
- [ ] A boolean that does not read as an assertion, or is named negatively
- [ ] A number or duration with no unit in the name
- [ ] A magic number or magic string not extracted to a named constant
- [ ] A class named with a verb, or with a meaningless `Manager`/`Helper`/`Util` suffix
- [ ] A function whose name does not describe everything it does
- [ ] An invented abbreviation, or an unpronounceable name
- [ ] Casing that does not match the table above for the language
- [ ] Two names in the same module that differ only in noise words
