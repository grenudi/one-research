(ns probe.sumsq
  "One small function, lowered through Clojure's chain and the JVM's: each layer printed by layers.clj.")

(defn sum-sq
  "The sum of the squares of xs."
  [xs]
  (let [sq (fn [x] (* x x))]
    (reduce + (map sq xs))))

(defn -main [& _]
  ;; enough calls for HotSpot's tiers to compile sum-sq (watched with -XX:+PrintCompilation)
  (let [xs (vec (range 1000))]
    (dotimes [_ 20000] (sum-sq xs))
    (println "sum-sq of 0..999:" (sum-sq xs))))
