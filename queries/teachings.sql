-- What was read outside our field - philosophy, ecology - notion by notion: what each says, how it stands to its
-- neighbours, and the insight of ours it feeds.
-- --tradition  string?  one tradition: hegel | heidegger | buddhism | zen | ecology | neighbour
-- --feeds      string?  the teachings behind one insight
SELECT tradition, id, name, feeds, says, relates, sources FROM teachings
 WHERE ($tradition IS NULL OR tradition = $tradition) AND ($feeds IS NULL OR feeds = $feeds) ORDER BY tradition, id;
