-- Who in the world grasps each of our notions best, by our judgment: the ranked teachings per notion, with why.
-- --notion  string?  one notion (a notion of kind insight; every notion when not given)
SELECT n.name AS notion, t.rank, t.name AS who, t.tradition AS field, t.domain, t.mode, t.why
  FROM teachings t JOIN notions n ON n.id = t.feeds
 WHERE t.rank IS NOT NULL AND ($notion IS NULL OR t.feeds = $notion) ORDER BY n.name, t.rank;
