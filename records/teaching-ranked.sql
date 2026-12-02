-- Where a teaching stands among all that grasp the same notion - 1 grasps it best - by our judgment, with the reason.
-- --id    string    the teaching
-- --rank  integer   its place for the notion it feeds
-- --why   string    why there: how directly it holds the notion, how long it has worked, whether it is tested
UPDATE teachings SET rank = $rank, why = $why WHERE id = $id;
