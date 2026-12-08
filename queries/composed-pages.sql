-- The composed pages, as the index of docs/composed/: each page written whole by one query, with what it holds
-- and the subject it answers, the front page first; how they are made and checked below. Written with the others
-- by bin/compose-pages.sh (its row is docs/composed/README.md). One row per block, in order:
SELECT 0 AS ord, '# The composed pages' || chr(10) || chr(10)
    || '*Each page here is the answer of one query, written down whole from the rows of this base - never by hand. The pages one per table are made on demand, not kept: `tad render` writes them into docs/ (or ask `tad q`). The front page for any reader is [OVERVIEW.md](../../OVERVIEW.md).*' || chr(10) AS md
UNION ALL SELECT 1, '| Page | What it holds | Subject | Query |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| [' || CASE WHEN page = 'OVERVIEW.md' THEN 'OVERVIEW' ELSE regexp_extract(regexp_replace(page, '^docs/composed/', ''), '^(.+)\.md$', 1) END || '](' || CASE WHEN page = 'OVERVIEW.md' THEN '../../OVERVIEW.md' ELSE regexp_replace(page, '^docs/composed/', '') END || ') | '
        || replace(brief, '|', '/') || ' | `' || about || '` | `tad q ' || query || '` |', chr(10)
        ORDER BY page <> 'OVERVIEW.md', page) || chr(10)
    FROM composed_pages WHERE page <> 'docs/composed/README.md'
UNION ALL SELECT 1.5, '## The folders' || chr(10) || chr(10)
    || 'A page sits at the top here when it answers one of our questions; a kind of page that is not an answer has its own folder (decision `2026-12-08-composed-pages-may-have-a-folder`).' || chr(10) || chr(10)
    || '| Folder | What its pages are | Pages |' || chr(10) || '|---|---|---|' || chr(10)
    || string_agg('| `' || folder || '/` | ' || CASE folder
           WHEN 'how-is' THEN 'How a thing of the world works - the Rust compilation pipeline, say - in plain words with exact names and where each lives; a research page draws on it by link and by the same rows'
           WHEN 'concepts' THEN 'A concept of ours, one page each - what it is, where it came from, the decisions it rests on - composed from the same rows as the research it came out of'
           ELSE 'not said yet' END || ' | ' || n || ' |', chr(10) ORDER BY folder) || chr(10)
    FROM (SELECT regexp_extract(page, '^docs/composed/([a-z0-9-]+)/', 1) AS folder, count(*) AS n FROM composed_pages
           WHERE regexp_matches(page, '^docs/composed/[a-z0-9-]+/') GROUP BY 1)
UNION ALL SELECT 2, '## How a page is made and kept' || chr(10) || chr(10)
    || 'A composed page is a row of `composed_pages` (`ikb composed-page --page docs/composed/NAME.md --query NAME --about SUBJECT --brief ...`) and a named query, `queries/NAME.sql`, whose `md` column is the page in order. `sh bin/compose-pages.sh` writes every page from its query; CI runs it after `tad render` and fails when a page is not what its query writes, so a page is renewed in the same change as the rows it is made of. How the pages are laid out and why: decision `2026-12-07-composed-pages-are-rows-and-checked` (`tad q row --id 2026-12-07-composed-pages-are-rows-and-checked`).' || chr(10)
ORDER BY ord;
