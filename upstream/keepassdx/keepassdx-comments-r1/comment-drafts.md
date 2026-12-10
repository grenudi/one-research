# KeePassDX: comment drafts, first round (2026-12-11)

From rl-k-ih (research-lead, KeePassDX issue help). **Nothing has been posted.** Each draft is for the author to read, change and post himself, or to drop.

Source checked: a read-only clone of Kunzisoft/KeePassDX at `~/build/KeePassDX`: `develop` at 3456cae9a (2026-12-08) and the tags 4.4.0 through 4.6.0. The wiki was cloned to `~/build/KeePassDX.wiki`.

## Before posting: the project's stance on AI

CONTRIBUTING.md, "Development Assistance", covers **pull requests only**. AI tools are allowed. A PR must name every code-generation tool used ("specific model preferably local and fully open source"). The contributor must state they reviewed, tested and understood every line, and the maintainer prefers models trained on data with proper usage rights. Nothing in it covers issue comments, and nothing refuses AI help.

What this means for us:
- The comments below are the author's own posts. Each one rests on a file:line or a commit he can open himself.
- Any later PR has to disclose Claude by name and carry the author's own statement that he reviewed and tested it. Another contributor did this in PR #2823, and it was accepted for review.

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

**Why it helps:** this is a security issue the maintainer opened himself. His fix for it was dropped in a later build-config commit, so every release since 4.4.0 ships the debug logs. He probably doesn't know.

**Evidence:**
- 6cfa64aaf (2026-04-21, "fix: Autofill logs #2487 #2480", in 4.4.0beta01): added `app/proguard-rules.pro` with `-assumenosideeffects class android.util.Log { d(...); v(...) }` and set `minifyEnabled = true` for release.
- 2e3ab607b (2026-04-30, "Upgrade to 4.4.0_beta02 to fix release compilation…"): deleted `app/proguard-rules.pro` and set `minifyEnabled = false`.
- The release config at each tag: 4.4.0, 4.5.6, 4.5.8 and 4.6.0 have `isMinifyEnabled = false` and no `app/proguard-rules.pro`. 4.5.7 had minify on, but that was the Play Store obfuscation change (#2770), reverted in 4.5.8 by 11109ca12.
- On `develop`, `AutofillHelper.kt:177` still has `Log.d(TAG, "Set Autofill value $autofillValue for id $id")`, and `StructureParser.kt` has 34 `Log.d` calls with no `BuildConfig.DEBUG` guard.

**Comment:**
> The fix for this (6cfa64aaf, R8 stripping `Log.d`/`Log.v` in release) seems to have been undone in 2e3ab607b (4.4.0_beta02). That commit deleted `app/proguard-rules.pro` and set `minifyEnabled = false` again. Every tag since, 4.4.0 through 4.6.0, has `isMinifyEnabled = false` for release (4.5.7 aside, reverted in 4.5.8), so on `develop` `AutofillHelper.kt:177` (`Set Autofill value $autofillValue …`) and the 34 `Log.d` calls in `StructureParser.kt` still reach release builds.
>
> If turning minify back on is not wanted because of #2770, one option is guarding these calls with `BuildConfig.DEBUG` (`buildConfig = true` is already set in `app/build.gradle.kts`).

---

### 2. #2687: "Long notes are truncated": the 800-line cap is still in 4.6.0
https://github.com/Kunzisoft/KeePassDX/issues/2687

**Why it helps:** the maintainer said he could raise the 800-line cap to `INT_MAX`. The edit view was raised, but the read-only view was not. That also explains the reporter's "can be seen only in edit mode".

**Evidence:**
- `app/src/main/java/com/kunzisoft/keepass/view/ViewUtil.kt:83–92` (`develop`, the same in 4.6.0): `applyHiddenStyle(apply = false)` sets `maxLines = 800`. `TextFieldView.kt:265` calls it for every displayed field.
- `TextEditFieldView.kt:221`: `const val MAX_LINES_LIMIT = Integer.MAX_VALUE`, present since 4.5.3. This is why edit mode shows the full note.
- The 800 is the same at the tags 4.5.2, 4.5.3, 4.5.4, 4.5.5, 4.5.9 and 4.6.0.

**Comment:**
> For reference: in 4.6.0 and on `develop` the display view still caps unmasked fields at 800 lines (`ViewUtil.kt:91`, `applyHiddenStyle` → `maxLines = 800`, called from `TextFieldView.kt:265`). The edit view already uses `MAX_LINES_LIMIT = Integer.MAX_VALUE` (`TextEditFieldView.kt:221`), which is why the full note shows only in edit mode.

---

### 3. #2842 "Search by custom field name" — the same request as #2001
https://github.com/Kunzisoft/KeePassDX/issues/2842 (and https://github.com/Kunzisoft/KeePassDX/issues/2001)

**Why it helps:** it links two open requests that neither thread mentions, and confirms with the code what both reporters describe.

**Evidence:** `database/src/main/java/com/kunzisoft/keepass/database/search/SearchHelper.kt:262–271`. The "Other" search option matches only `field.protectedValue` of extra fields, never `field.name`. There are no cross-references between the two issues in either timeline.

**Comment:**
> Same request as #2001 ("Name of a Stringfield not searchable"). For reference, the "Other" option checks only the values of custom fields (`SearchHelper.kt:262–271` on `develop`, `checkSearchQuery(field.protectedValue…)`), never their names.

---

### 4. #2565 "Open database from external storage (question)" — a NAS through Samsung My Files
https://github.com/Kunzisoft/KeePassDX/issues/2565

**Why it helps:** the question has been open six months with no answer, and the answer is already in the wiki.

**Evidence:** the wiki page File-Manager-and-Sync. Its file-manager table lists Samsung "My Files" as "Breaks the file link after a file modification". It lists RSAF (open source) as "Works: Yes" for remote services (SFTP, WebDAV and others, through rclone). The "Synchronization application" section covers keeping a local copy in sync. The FAQ says network access is the file manager's job, not KeePassDX's.

**Comment:**
> KeePassDX only opens what a document provider offers in the system file picker. Samsung My Files' network locations aren't offered there, and the wiki lists My Files as breaking the link after a modification: https://github.com/Kunzisoft/KeePassDX/wiki/File-Manager-and-Sync#file-manager-list
>
> Two ways from the same page. Use a file manager that exposes the NAS as a document provider (e.g. RSAF, listed as working, if your NAS offers SFTP or WebDAV). Or keep a local copy in sync with a sync app (see "Synchronization application" there) and open that local file.

*(Before posting, the author may want to check that his NAS offers SFTP or WebDAV. If he doesn't know, just cut the parenthesis.)*

---

### 5. #2222 "Support for tel:-Uri in Url field" — the same request as #1852
https://github.com/Kunzisoft/KeePassDX/issues/2222 (and https://github.com/Kunzisoft/KeePassDX/issues/1852)

**Why it helps:** it links two duplicate requests. Neither timeline references the other.

**Evidence:** `app/src/main/java/com/kunzisoft/keepass/view/TextFieldView.kt:298` (`develop`): fields are linked with `Linkify.WEB_URLS or Linkify.EMAIL_ADDRESSES` only, so `tel:` is never clickable.

**Comment:**
> Same request as #1852 ("tel: URL scheme for the URL field"). In the current code, field values get links only for web URLs and e-mail addresses (`TextFieldView.kt:298`, `Linkify.WEB_URLS or Linkify.EMAIL_ADDRESSES`), so adding `Linkify.PHONE_NUMBERS`, or handling `tel:` explicitly, would be the place.

---

### 6. #2833 "WearOS version" — the same request as #1186 and #1026
https://github.com/Kunzisoft/KeePassDX/issues/2833

**Why it helps:** it links a new request to the maintainer's own two older Wear OS issues, so the votes land in one place. None of the three references the others.

**Comment:**
> Related: #1186 "Adapt app to Wear OS" and #1026 "smart watches on WearOS", both opened by the maintainer.

---

### 7. #2840 "Remove unlocking by param": done on `develop`, but tagged #2659
https://github.com/Kunzisoft/KeePassDX/issues/2840

**Why it helps:** it's a small bookkeeping fix for the maintainer. The commit and the 4.6.1 changelog line for this issue cite #2659 (an unrelated passkey request), so neither issue will be linked correctly when 4.6.1 ships.

**Evidence:** 3456cae9a (2026-12-08) "fix: Remove unlocking by param #2659" changes `MainCredentialActivity.kt`. `CHANGELOG` on `develop` (4.6.1) reads "Remove unlocking by param #2659". The commit that actually belongs to #2659 is b9603da67, "Improve Passkey signature if the applicationId is a browser #2659".

**Comment:**
> Looks done on `develop` in 3456cae9a. The commit and the 4.6.1 CHANGELOG line cite #2659 instead of this issue, so the reference won't link here.

*(It's optional and the lowest-value one. Drop it if the author would rather not comment on the maintainer's own trackers.)*

---

## Later: fixes that need a PR (not started)

Each PR must follow CONTRIBUTING: name Claude as the tool, and carry the author's own statement that he reviewed, tested and understood every line.

1. **#2687:** `ViewUtil.kt:91`, `maxLines = 800` → the same `Integer.MAX_VALUE` limit the edit view uses. One line, though the maintainer may want a "show more" instead of endless scroll.
2. **#2487:** guard the autofill `Log.d` calls (`AutofillHelper.kt:177`, `StructureParser.kt`) with `BuildConfig.DEBUG`, or strip them some other way that doesn't need minify. Ask in the issue first, since #2770 shows minify is a sensitive topic.
3. **#2842 / #2001:** a "field names" search option in `SearchParameters` and `SearchHelper`. It's a feature, so it needs the maintainer's yes first.
4. **#2222 / #1852:** linking `tel:` in `TextFieldView.kt:298`.

## A lead, not a comment: #2492, "Database not locking after screen lock"

The screen-off lock runs through `LockReceiver` (`utils/BroadcastAction.kt:51–118`). It is skipped entirely while the global `TimeoutHelper.temporarilyDisableLock` is true. The flag is set at the start of every database task (`DatabaseTaskNotificationService.kt:401`) and cleared only in that task's result callback (`:456`). Two things don't hold up as I read it:
- it is one flag shared by concurrent tasks (`mActionRunning` counts them);
- if the result callback is never reached, nothing else clears it.

Either one would leave the app never locking for days, which matches the report. This is a hypothesis from reading the code, not a check, so there is no draft. To turn it into a draft, someone would need to read `executeAction`'s error path, or reproduce it with a log line.
