-- An example of a notion: a small everyday case from widely used tools (an example of that notion is replaced).
-- --about         string    the notion it illustrates
-- --says          string    one or two sentences of prose: the everyday case (at most 700 characters)
-- --before        string?   a few lines: the way that guesses, copies or assumes
-- --after         string?   a few lines: the way that asks the thing that knows
-- --before-label  string?   what the first snippet is called (default: Guessing from text)
-- --after-label   string?   what the second snippet is called (default: Asking the thing that knows)
-- --lang          string = sh   the snippets' language: sh | sql | ini | toml | rust | text
-- --after-lang    string?   the second snippet's language, where it differs
DELETE FROM examples WHERE about = $about;
INSERT INTO examples (about, says, before_label, before, after_label, after, lang, after_lang, tried)
VALUES ($about, $says, $before_label, $before, $after_label, $after, $lang, $after_lang, current_date);
