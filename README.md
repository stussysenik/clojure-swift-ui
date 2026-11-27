# Clojure–Fortran–SwiftUI Spatial Platform

Fortran matrices travel through a Clojure HTTP API into a Metal-backed SwiftUI view.

**Reviewed 2026-11-27** · 2026-05-29 → 2026-05-29 · 1 commit

- **What it is** — A three-language stack: Clojure server, Fortran shared library, SwiftUI/Metal client.
- **Focus** — Keep the numeric kernel in one place while several frontends consume the same transforms.
- **Learning outcome** — Call native Fortran from the JVM via JNA and render the result on Apple GPUs.
- **Innovation** — The JVM reaches the `.dylib` through a hand-written JNA binding, so matrix math is never reimplemented in Clojure or Swift.
- **Build** — one-day build, 1 commit

## Screenshots / evidence

No captured visual surface — no simulator or browser capture exists in this repo.

## Run

```bash
cd src/fortran
gfortran -shared -fPIC -o libspatial.dylib spatial.f90
lein deps
lein ring server
java -cp "src/clj:src/java:$(lein classpath)" spatial.core
cd swift-spatial
swift run
```

## Details

- The backend listens on `http://localhost:3000`.
- Endpoints include `/api/identity`, `/api/translate/:x/:y/:z`, `/api/rotate-z/:angle`, and `/api/grid/animated?...`.
