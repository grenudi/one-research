;; Prints each layer of Clojure's chain for probe.sumsq/sum-sq, from text to the class the JVM loads.
;; Run by run.sh; its output is layers.txt beside it.
(require '[clojure.pprint :refer [pprint]]
         '[clojure.walk :refer [macroexpand-all]])
(import '[clojure.lang Compiler Compiler$C LispReader LineNumberingPushbackReader])

(def text (slurp "src/probe/sumsq.clj"))
(defn section [title] (println) (println (str "== " title)))

(section "1. text: what the reader is given")
(println (subs text (.indexOf text "(defn sum-sq") (.indexOf text "(defn -main")))

(section "2. read: LispReader turns text into data - lists, vectors, symbols")
(def forms (with-open [r (LineNumberingPushbackReader. (java.io.StringReader. text))]
             (doall (take-while #(not= % ::eof) (repeatedly #(LispReader/read r false ::eof false))))))
(def form (second forms))
(pprint form)
(println "types:" (map (comp #(.getSimpleName ^Class %) class) form))
(println "metadata the reader kept on the form:" (meta form))

(section "3. macroexpand: macros (Clojure functions) rewrite the data until only special forms remain")
(println "one step, defn ->") (pprint (macroexpand-1 form))
(println "all the way down ->") (binding [*print-meta* false] (pprint (macroexpand-all form)))
(println "special forms the compiler knows (Compiler/specials):" (sort (map str (keys Compiler/specials))))

(section "4. analyze: Compiler.analyze (Java) turns the expanded data into a tree of Expr objects")
(def expr (Compiler/analyze Compiler$C/EVAL (macroexpand-all '(fn [xs] (let [sq (fn [x] (* x x))] (reduce + (map sq xs)))))))
;; `instance? Compiler$Expr` is refused from outside clojure.lang (IllegalAccessError): the interface is
;; package-private, so a node is known here by the package of its class, and its fields read by reflection.
(defn compiler-class? [o] (and o (.startsWith (.getName (class o)) "clojure.lang.Compiler$")))
(defn all-fields [^Class c]
  (when (and c (.startsWith (.getName c) "clojure.lang.")) (concat (.getDeclaredFields c) (all-fields (.getSuperclass c)))))
;; The analyzer's result is a graph, not a tree: a method points back to its fn (objx) and its enclosing
;; method (parent), a use of a local points at the one LocalBinding it shares with its definition (b), and
;; locals-clearing paths (clear*) point up. Those edges are left out of the walk so the tree prints.
(def back-edges #{"objx" "parent" "b" "clearPathRoot" "clearRoot" "clearPath" "argLocals"})
(defn node [o depth]
  (let [n (.getSimpleName (class o))]
    (if (pos? depth)
      (let [kids (into (sorted-map)
                       (for [f (all-fields (class o))
                             :when (not (java.lang.reflect.Modifier/isStatic (.getModifiers f)))
                             ;; back edges and shared nodes, printed once as a count below, not walked
                             :when (not (back-edges (.getName f)))
                             :let [_ (.setAccessible f true) v (.get f o)]
                             :when (or (compiler-class? v)
                                       (and (instance? java.util.List v) (some compiler-class? v)))]
                         [(.getName f) (if (instance? java.util.List v)
                                         (mapv #(if (compiler-class? %) (node % (dec depth)) (str %)) v)
                                         (node v (dec depth)))]))]
        (if (seq kids) {n kids} n))
      n)))
(println "root:" (.getSimpleName (class expr)) "- class public?" (java.lang.reflect.Modifier/isPublic (.getModifiers (class expr)))
         "- its interface Compiler$Expr public?" (java.lang.reflect.Modifier/isPublic (.getModifiers (Class/forName "clojure.lang.Compiler$Expr"))))
(pprint (node expr 9))
(println "A Clojure program reaches this tree only by reflection, as above: no Clojure function reads or changes it.")

(section "5. emit: the Expr tree emits JVM bytecode through ASM (vendored as clojure.asm); compile writes it as .class files")
(binding [*compile-path* "classes"] (compile 'probe.sumsq))
(println "classes written:" (sort (map #(.getName %) (filter #(.startsWith (.getName %) "sumsq") (.listFiles (java.io.File. "classes/probe"))))))
