# Prints every layer of probe.sumsq/sum-sq into layers.txt: Clojure's chain (layers.clj), then the JVM's.
# SRC is a folder holding clojure (clojure-1.12.8), spec.alpha (v0.5.238), core.specs.alpha (v0.4.74), and
# CLASSES the output of `javac -d CLASSES $(find SRC/clojure/src/jvm -name '*.java')` plus clojure/version.properties
# holding version=1.12.8 (what Maven writes from src/resources); run from this folder:
#   sh run.sh SRC CLASSES > layers.txt 2>&1
CP="$2:$1/clojure/src/clj:$1/spec.alpha/src/main/clojure:$1/core.specs.alpha/src/main/clojure:src:classes"
mkdir -p classes
java -cp "$CP" clojure.main layers.clj
echo
echo "== 6. bytecode: what the JVM is given for sum-sq (javap -c, the invoke method)"
javap -c -p -cp classes 'probe.sumsq$sum_sq'
echo
echo "== 7. class loading: the JVM loads, verifies and links the classes (-Xlog:class+load, ours only)"
echo "-- 7a. from source: Clojure compiles each form as it loads and defines its classes in memory (DynamicClassLoader)"
java -Xlog:class+load -cp "${CP%:classes}" clojure.main -m probe.sumsq | grep -E 'probe\.sumsq|sum-sq of'
echo "-- 7b. ahead of time: the same classes read from the .class files compile wrote in 5"
java -Xlog:class+load -cp "$CP" clojure.main -m probe.sumsq | grep -E 'probe\.sumsq|sum-sq of' | sed 's| source: file:.*| source: classes/ (written in 5)|'
echo
echo "== 8. JIT: HotSpot interprets, then compiles hot methods in tiers 1-4 (C1 then C2) (-XX:+PrintCompilation, ours only)"
java -XX:+PrintCompilation -cp "$CP" clojure.main -m probe.sumsq | grep -E 'probe\.sumsq|made not entrant|sum-sq of' | grep -E 'probe|sum-sq of'
echo
echo "== 9. machine code: -XX:+PrintAssembly needs the hsdis disassembler plugin"
java -XX:+UnlockDiagnosticVMOptions -XX:+PrintAssembly -XX:CompileCommand=quiet -XX:CompileCommand='print,probe.sumsq$sum_sq::invoke' -cp "$CP" clojure.main -m probe.sumsq 2>&1 | grep -iE 'hsdis|Could not load|sum-sq of|^ *0x' | head -4
rm -rf classes
