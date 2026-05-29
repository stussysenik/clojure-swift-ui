; project.clj - Spatial Computing Backend
(defproject spatial "0.1.0"
  :description "Clojure-Fortran spatial computation backend"
  :dependencies [[org.clojure/clojure "1.11.1"]
                 [compojure "1.7.1"]
                 [ring "2.0.0"]
                 [net.java.jna/jna "5.14.0"]
                 [cheshire "5.12.0"]]
  :source-paths ["src/clj" "src/java"]
  :java-source-paths ["src/java"]
  :native-library-paths ["src/fortran"]
  :jvm-opts ["-Xdylib.path=src/fortran"]
  :profiles {:uberjar {:aot :all}})