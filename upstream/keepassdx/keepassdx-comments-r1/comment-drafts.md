# KeePassDX: comment drafts, first round (2026-12-11, reworked on the author's turn 3)

From rl-k-ih (research-lead, KeePassDX issue help). **Nothing has been posted.** Each draft is for the author to read, change and post himself, or to drop.

Source checked: a read-only clone of Kunzisoft/KeePassDX at `~/build/KeePassDX`: `develop` at 3456cae9a (2026-12-08) and the tags 4.4.0 through 4.6.0. The wiki was cloned to `~/build/KeePassDX.wiki`.

**Reworked on the author's turn 3.** Each comment now carries its own reasoning and evidence, written as observations the maintainer can check. Every file:line and commit is a link pinned to a commit sha:
- `develop` = `3456cae9aa29c3968ca24b4e49ac01a05ca3ad07`, still the tip of `develop` on 2026-12-11;
- 4.6.0 = `0889f07ebc077d98d5b9e4629c9b341484387dff`.

Each comment ends with the same closed `<details>` block, written out in full so each comment can be copied whole. "Why it helps" stays above each comment, for us.

## The block, the same in all 7

```markdown
<details><summary>How this was found</summary>

I found this with the help of Claude Code (Claude Opus 5.5), using an agent setup that is public as [ideal-agent](https://github.com/grenudi/ideal-agent). I read and checked everything above myself before posting. I'm doing this only to help where I can: I've used KeePassDX since the first time I tried it, and making a new entry is soothing every time, because it is nice, simple and beautiful.

</details>
```

## Before posting: the project's stance on AI

CONTRIBUTING.md, "Development Assistance", covers **pull requests only**. AI tools are allowed. A PR must name every code-generation tool used ("specific model preferably local and fully open source"). The contributor must state they reviewed, tested and understood every line. Nothing in it covers issue comments, and nothing refuses AI help. The block above names the model, as CONTRIBUTING asks for PRs. Any later PR needs the same disclosure, plus the author's own statement that he reviewed and tested it.

## The skim, in numbers

There are 578 open issues and 10 open PRs, pulled in one paginated `gh` list.

| Group | About how many | Notes |
|---|---|---|
| Feature requests (`feature` label only) | 427 | These need the maintainer. I scanned titles for duplicates and for things already shipped. |
| Bugs | 80 | Mostly device- or provider-specific. Many already have the maintainer's answer or a request for a test database. |
| Ergonomics / UI | 36 | Need the maintainer. |
| Questions | 32 | Most old ones are already answered by the maintainer and just never closed. |
| Out of scope / FileSync | 29 / 12 | File-provider behaviour. The wiki already covers most of them. |
| Security | 7 | Three were opened by the maintainer himself (#2485–#2487); one has quietly regressed (draft 1). |
| Wiki / translation / help wanted / wontfix | 7 / 1 / 4 / 2 | |
| Unlabeled | 4 | |

I checked every issue number cited in CHANGELOG or the git log against the open list (26 hits) to find issues that are already fixed but still open. Most turned out to be partial fixes the maintainer is tracking on purpose (#1793, #1716, #2581, #553 and others), so they need no comment. One turned out to be a regression (draft 1).

Old questions that are answered but still open (#968, #973, #1036, #1081, #1086, #1497, #1505, #2026, #2638 and others) are left alone. A third-party "please close" adds noise.

The PRs got no drafts. The open threads on them are between the PR authors and the maintainer, and #2573 already links both of its PRs (#2572 and #2806).

---

## Ranked drafts

### 1. #2487: "AutofillValue logged in debug output" — the fix was undone before 4.4.0
https://github.com/Kunzisoft/KeePassDX/issues/2487

**Why it helps (for us):** this is a security issue the maintainer opened himself. His fix for it was dropped in a later build-config commit, so every release since 4.4.0 ships the debug logs. He probably doesn't know.

**Comment:**

> It looks like the fix for this was undone before 4.4.0, so these logs are back in release builds:
>
> - [6cfa64a](https://github.com/Kunzisoft/KeePassDX/commit/6cfa64aaf89a230d388f2a58dfa2425ae3292a28) added `app/proguard-rules.pro` (`-assumenosideeffects` on `Log.d`/`Log.v`) and turned on `minifyEnabled` for release.
> - [2e3ab60](https://github.com/Kunzisoft/KeePassDX/commit/2e3ab607bbdab7d4cb2ae5d1dd3bc1b504eaf579) (4.4.0_beta02) deleted that file and set `minifyEnabled = false` again.
> - Every tag since, through 4.6.0, builds release with [`isMinifyEnabled = false`](https://github.com/Kunzisoft/KeePassDX/blob/3456cae9aa29c3968ca24b4e49ac01a05ca3ad07/app/build.gradle.kts#L41). 4.5.7 had it on for #2770, reverted in [11109ca](https://github.com/Kunzisoft/KeePassDX/commit/11109ca12f32cd096780bab17def76df2af6f52b).
> - So [`AutofillHelper.kt:177`](https://github.com/Kunzisoft/KeePassDX/blob/3456cae9aa29c3968ca24b4e49ac01a05ca3ad07/app/src/main/java/com/kunzisoft/keepass/credentialprovider/autofill/AutofillHelper.kt#L177) (`Set Autofill value $autofillValue …`) and the 34 `Log.d` calls in [`StructureParser.kt`](https://github.com/Kunzisoft/KeePassDX/blob/3456cae9aa29c3968ca24b4e49ac01a05ca3ad07/app/src/main/java/com/kunzisoft/keepass/credentialprovider/autofill/StructureParser.kt) reach release builds again.
>
> If minify stays off because of #2770, guarding these calls with `BuildConfig.DEBUG` would work without it. [`buildConfig = true`](https://github.com/Kunzisoft/KeePassDX/blob/3456cae9aa29c3968ca24b4e49ac01a05ca3ad07/app/build.gradle.kts#L46) is already set.
>
> <details><summary>How this was found</summary>
>
> I found this with the help of Claude Code (Claude Opus 5.5), using an agent setup that is public as [ideal-agent](https://github.com/grenudi/ideal-agent). I read and checked everything above myself before posting. I'm doing this only to help where I can: I've used KeePassDX since the first time I tried it, and making a new entry is soothing every time, because it is nice, simple and beautiful.
>
> </details>

---

### 2. #2687: "Long notes are truncated": the 800-line cap is still in 4.6.0
https://github.com/Kunzisoft/KeePassDX/issues/2687

**Why it helps (for us):** the maintainer said he could raise the 800-line cap to `INT_MAX`. The edit view was raised, but the read-only view was not. That also explains the reporter's "can be seen only in edit mode".

**Comment:**

> The edit view no longer has a line limit, but the read-only view still stops at 800 lines. That fits the report: the whole note shows only in edit mode.
>
> - Read-only: [`TextFieldView.kt:265`](https://github.com/Kunzisoft/KeePassDX/blob/3456cae9aa29c3968ca24b4e49ac01a05ca3ad07/app/src/main/java/com/kunzisoft/keepass/view/TextFieldView.kt#L265) calls [`applyHiddenStyle`](https://github.com/Kunzisoft/KeePassDX/blob/3456cae9aa29c3968ca24b4e49ac01a05ca3ad07/app/src/main/java/com/kunzisoft/keepass/view/ViewUtil.kt#L83-L92), which sets `maxLines = 800` for unmasked text ([`ViewUtil.kt:91`](https://github.com/Kunzisoft/KeePassDX/blob/3456cae9aa29c3968ca24b4e49ac01a05ca3ad07/app/src/main/java/com/kunzisoft/keepass/view/ViewUtil.kt#L91)). It is the same in 4.6.0.
> - Edit: [`TextEditFieldView.kt:221`](https://github.com/Kunzisoft/KeePassDX/blob/3456cae9aa29c3968ca24b4e49ac01a05ca3ad07/app/src/main/java/com/kunzisoft/keepass/view/TextEditFieldView.kt#L221), `MAX_LINES_LIMIT = Integer.MAX_VALUE`.
>
> <details><summary>How this was found</summary>
>
> I found this with the help of Claude Code (Claude Opus 5.5), using an agent setup that is public as [ideal-agent](https://github.com/grenudi/ideal-agent). I read and checked everything above myself before posting. I'm doing this only to help where I can: I've used KeePassDX since the first time I tried it, and making a new entry is soothing every time, because it is nice, simple and beautiful.
>
> </details>

---

### 3. #2842 "Search by custom field name" — the same request as #2001
https://github.com/Kunzisoft/KeePassDX/issues/2842

**Why it helps (for us):** it links two open requests that neither thread mentions, and confirms with the code what both reporters describe.

**Comment:**

> This looks like the same request as #2001 ("Name of a Stringfield not searchable"). The code matches what both describe: with "Other" checked, search compares each custom field's value, never its name ([`SearchHelper.kt:262-271`](https://github.com/Kunzisoft/KeePassDX/blob/3456cae9aa29c3968ca24b4e49ac01a05ca3ad07/database/src/main/java/com/kunzisoft/keepass/database/search/SearchHelper.kt#L262-L271), `checkSearchQuery(field.protectedValue…)`).
>
> <details><summary>How this was found</summary>
>
> I found this with the help of Claude Code (Claude Opus 5.5), using an agent setup that is public as [ideal-agent](https://github.com/grenudi/ideal-agent). I read and checked everything above myself before posting. I'm doing this only to help where I can: I've used KeePassDX since the first time I tried it, and making a new entry is soothing every time, because it is nice, simple and beautiful.
>
> </details>

---

### 4. #2565 "Open database from external storage (question)" — a NAS through Samsung My Files
https://github.com/Kunzisoft/KeePassDX/issues/2565

**Why it helps (for us):** the question has been open six months with no answer, and the answer is already in the wiki.

**Comment:**

> KeePassDX opens files only through the system file picker. It leaves network access to the file manager on purpose ([FAQ](https://github.com/Kunzisoft/KeePassDX/wiki/FAQ#how-do-i-open-my-database-file-from-a-cloud)), so the NAS has to show up in that picker through some app. The wiki's [file manager list](https://github.com/Kunzisoft/KeePassDX/wiki/File-Manager-and-Sync#file-manager-list) also notes that Samsung My Files "breaks the file link after a file modification", which would explain "access revoked" after reopening.
>
> Two ways from that page:
> - a file manager that puts the NAS in the picker, e.g. RSAF (open source, listed as working), if the NAS offers SFTP or WebDAV;
> - a sync app that keeps a local copy ([Synchronization application](https://github.com/Kunzisoft/KeePassDX/wiki/File-Manager-and-Sync#synchronization-application)), and then opening that local file.
>
> <details><summary>How this was found</summary>
>
> I found this with the help of Claude Code (Claude Opus 5.5), using an agent setup that is public as [ideal-agent](https://github.com/grenudi/ideal-agent). I read and checked everything above myself before posting. I'm doing this only to help where I can: I've used KeePassDX since the first time I tried it, and making a new entry is soothing every time, because it is nice, simple and beautiful.
>
> </details>

*(There's no code to pin here; the wiki pages can't be linked to a commit. Before posting, the author may want to check whether the reporter's NAS offers SFTP or WebDAV. If he doesn't know, the "if" already covers it.)*

---

### 5. #2222 "Support for tel:-Uri in Url field" — the same request as #1852
https://github.com/Kunzisoft/KeePassDX/issues/2222

**Why it helps (for us):** it links two duplicate requests. Neither timeline references the other.

**Comment:**

> Same request as #1852. In the current code, field values get links only for web addresses and e-mail ([`TextFieldView.kt:298`](https://github.com/Kunzisoft/KeePassDX/blob/3456cae9aa29c3968ca24b4e49ac01a05ca3ad07/app/src/main/java/com/kunzisoft/keepass/view/TextFieldView.kt#L298), `Linkify.WEB_URLS or Linkify.EMAIL_ADDRESSES`), so a `tel:` value is shown but never clickable. That line looks like the place to add `Linkify.PHONE_NUMBERS` or handle `tel:`.
>
> <details><summary>How this was found</summary>
>
> I found this with the help of Claude Code (Claude Opus 5.5), using an agent setup that is public as [ideal-agent](https://github.com/grenudi/ideal-agent). I read and checked everything above myself before posting. I'm doing this only to help where I can: I've used KeePassDX since the first time I tried it, and making a new entry is soothing every time, because it is nice, simple and beautiful.
>
> </details>

---

### 6. #2833 "WearOS version" — the same request as #1186 and #1026
https://github.com/Kunzisoft/KeePassDX/issues/2833

**Why it helps (for us):** it links a new request to the maintainer's own two older Wear OS issues, so the votes land in one place. None of the three references the others.

**Comment:**

> Related: #1186 "Adapt app to Wear OS" and #1026 "smart watches on WearOS", both opened by the maintainer, so the interest can gather in one place.
>
> <details><summary>How this was found</summary>
>
> I found this with the help of Claude Code (Claude Opus 5.5), using an agent setup that is public as [ideal-agent](https://github.com/grenudi/ideal-agent). I read and checked everything above myself before posting. I'm doing this only to help where I can: I've used KeePassDX since the first time I tried it, and making a new entry is soothing every time, because it is nice, simple and beautiful.
>
> </details>

*(It has no reasoning to fold in: it is only a link. The block reads heavier than the one-line comment, so the author may post this one without it.)*

---

### 7. #2840 "Remove unlocking by param": done on `develop`, but tagged #2659
https://github.com/Kunzisoft/KeePassDX/issues/2840

**Why it helps (for us):** it's a small bookkeeping fix for the maintainer. The commit and the 4.6.1 changelog line for this issue cite #2659 (an unrelated passkey request), so neither issue will be linked correctly when 4.6.1 ships.

**Comment:**

> This looks done on `develop` in [3456cae](https://github.com/Kunzisoft/KeePassDX/commit/3456cae9aa29c3968ca24b4e49ac01a05ca3ad07). The commit and its line in the 4.6.1 [`CHANGELOG`](https://github.com/Kunzisoft/KeePassDX/blob/3456cae9aa29c3968ca24b4e49ac01a05ca3ad07/CHANGELOG#L1-L3) cite #2659 (the passkey request, fixed in [b9603da](https://github.com/Kunzisoft/KeePassDX/commit/b9603da671eecb1808f7484af20e4413dcb6203a)) instead of this issue, so the reference won't link here.
>
> <details><summary>How this was found</summary>
>
> I found this with the help of Claude Code (Claude Opus 5.5), using an agent setup that is public as [ideal-agent](https://github.com/grenudi/ideal-agent). I read and checked everything above myself before posting. I'm doing this only to help where I can: I've used KeePassDX since the first time I tried it, and making a new entry is soothing every time, because it is nice, simple and beautiful.
>
> </details>

*(It's optional and the lowest-value one. As with 6, the block is heavier than the note itself.)*

---

## Later: fixes that need a PR (not started)

Each PR must follow CONTRIBUTING: name Claude Opus 5.5 as the tool, and carry the author's own statement that he reviewed, tested and understood every line.

1. **#2687:** `ViewUtil.kt:91`, `maxLines = 800` → the same `Integer.MAX_VALUE` limit the edit view uses. One line, though the maintainer may want a "show more" instead of endless scroll.
2. **#2487:** guard the autofill `Log.d` calls (`AutofillHelper.kt:177`, `StructureParser.kt`) with `BuildConfig.DEBUG`, or strip them some other way that doesn't need minify. Ask in the issue first, since #2770 shows minify is a sensitive topic.
3. **#2842 / #2001:** a "field names" search option in `SearchParameters` and `SearchHelper`. It's a feature, so it needs the maintainer's yes first.
4. **#2222 / #1852:** linking `tel:` in `TextFieldView.kt:298`.

## A lead, not a comment: #2492, "Database not locking after screen lock"

The screen-off lock runs through `LockReceiver` (`utils/BroadcastAction.kt:51–118`). It is skipped entirely while the global `TimeoutHelper.temporarilyDisableLock` is true. The flag is set at the start of every database task (`DatabaseTaskNotificationService.kt:401`) and cleared only in that task's result callback (`:456`). Two things don't hold up as I read it:
- it is one flag shared by concurrent tasks (`mActionRunning` counts them);
- if the result callback is never reached, nothing else clears it.

Either one would leave the app never locking for days, which matches the report. This is a hypothesis from reading the code, not a check, so there is no draft. To turn it into a draft, someone would need to read `executeAction`'s error path, or reproduce it with a log line.
