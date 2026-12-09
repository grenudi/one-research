;; Counts the definitions graph a running Clojure program holds of itself, after loading probe.sumsq: namespaces
;; and vars as nodes; a namespace's interned vars, its refers and its aliases as edges. Run from this folder with the
;; classpath of run.sh less its classes folder: java -cp "$CP" clojure.main ns-graph.clj > ns-graph.txt
(require 'probe.sumsq)
(let [nss (all-ns)
      interns (reduce + (map (comp count ns-interns) nss))
      refers (reduce + (map (comp count ns-refers) nss))
      aliases (reduce + (map (comp count ns-aliases) nss))]
  (println "namespaces:" (count nss) "- vars interned:" interns "- refers:" refers "- aliases:" aliases)
  (println "probe.sumsq interns:" (sort (map str (keys (ns-interns 'probe.sumsq))))))
