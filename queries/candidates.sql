-- The systems of the world that hold a piece of "one", by family: what each types, its phone fit, our stance.
-- --family  string?  one family (every family when not given)
-- --stance  string?  one stance: adopt | contribute | learn | leave | unknown
SELECT family, id, stance, types, phone_fit, licence FROM candidates
 WHERE ($family IS NULL OR family = $family) AND ($stance IS NULL OR stance = $stance) ORDER BY family, id;
