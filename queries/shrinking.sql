-- Do string joins and copies shrink, place by place? Each place and kind: its first count, its latest, and the
-- change. A kind never counted in a place has no line: not known yet. For logic-shell the share of all shell is given.
SELECT f.place, f.kind, f.day AS first_day, f.count AS first, l.day AS latest_day, l.count AS latest, l.count - f.count AS change,
       CASE WHEN f.kind = 'logic-shell' THEN (SELECT round(100.0 * l.count / t.count) FROM measures t WHERE t.place = l.place AND t.day = l.day AND t.kind = 'shell-total' AND t.count > 0) END AS percent_of_shell
  FROM measures f JOIN measures l ON l.place = f.place AND l.kind = f.kind
 WHERE f.day = (SELECT min(day) FROM measures m WHERE m.place = f.place AND m.kind = f.kind)
   AND l.day = (SELECT max(day) FROM measures m WHERE m.place = f.place AND m.kind = f.kind)
 ORDER BY f.kind, l.count DESC, f.place;
