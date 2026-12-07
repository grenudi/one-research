-- The rulings on groups of candidates for a question: each whole group in or out, with its reason, and how many
-- candidates the group holds.
-- --question  string?  one question (every question when not given)
SELECT r.question, r.dimension, r.value, r.stance,
       (SELECT count(*) FROM candidates c WHERE CASE r.dimension WHEN 'memory' THEN c.memory WHEN 'purpose' THEN c.purpose
            WHEN 'lineage' THEN c.lineage WHEN 'maturity' THEN c.maturity WHEN 'typing' THEN c.typing
            WHEN 'satisfied_by' THEN c.satisfied_by WHEN 'with_rust' THEN c.with_rust
            WHEN 'boundary' THEN c.boundary WHEN 'swap' THEN c.swap
            WHEN 'passes' THEN c.passes WHEN 'contract' THEN c.contract WHEN 'transport' THEN c.transport
            WHEN 'views' THEN c.views WHEN 'cli' THEN c.cli END = r.value) AS candidates,
       r.why
  FROM rulings r WHERE ($question IS NULL OR r.question = $question) ORDER BY r.question, r.dimension, r.value;
