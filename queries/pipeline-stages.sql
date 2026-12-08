-- The stages of Rust's compilation, top to bottom, each with its substages: what lives there, what happens, what
-- does it (with where it is in the world) and what puts it on the pipeline.
-- --stage    string?  one stage's id: it and its substages
SELECT p.pos, coalesce(p.parent, '-') AS stage, p.id, p.name, coalesce(p.short || ': ' || p.short_for, '') AS short,
       p.lives, p.happens, p.done_by, p.where_url, p.started_by
  FROM pipeline_stages p
 WHERE ($stage IS NULL OR p.id = $stage OR p.parent = $stage)
 ORDER BY p.pos;
