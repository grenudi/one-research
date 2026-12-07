-- The symptoms of software's mess, each with the cause its evidence points to and who pays.
-- --root  string?  ignorance | no-contract | incentive | necessary
SELECT pos, id, name, root, who_pays, measured_here FROM symptoms
 WHERE ($root IS NULL OR root = $root) ORDER BY pos;
