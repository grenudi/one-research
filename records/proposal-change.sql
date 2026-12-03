-- One exact change a proposal asks of one place (a change of that proposal and place is replaced).
-- --proposal  string   the proposal's id
-- --place     string   repository and id inside it, e.g. software-engineering-canon: principles/dry
-- --kind      string   canon-principle | canon-practice | playbook-concept | practice | skill | card | idealkb
-- --how       string   amend | add
-- --current   string?  the text now, verbatim (absent for an addition)
-- --proposed  string   the text proposed (for an amendment, the whole text as it would read)
-- --read-at   string   the commit of the place's main it was read from
DELETE FROM proposal_changes WHERE proposal = $proposal AND place = $place;
INSERT INTO proposal_changes (proposal, place, kind, how, current, proposed, read_at)
VALUES ($proposal, $place, $kind, $how, $current, $proposed, $read_at);
