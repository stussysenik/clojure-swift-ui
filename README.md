# Clojure-Fortran-SwiftUI Spatial Computing Platform

A hybrid language platform connecting:
- **Clojure** (JVM) — Backend API and orchestration
- **Fortran** — High-performance numerical computing
- **SwiftUI + Metal** — Spatial animated UI on Apple platforms

## Architecture

```
┌─────────────┐      ┌──────────────┐      ┌─────────────────┐
│  Clojure    │ ──── │   Fortran    │ ──── │   SwiftUI       │
│  (Backend)  │ JNA  │  (.dylib)    │      │  + Metal        │
└─────────────┘      └──────────────┘      └─────────────────┘
```

## Quick Start

### 1. Compile Fortran Library
```bash
cd src/fortran
gfortran -shared -fPIC -o libspatial.dylib spatial.f90
```

### 2. Run Clojure Backend
```bash
lein deps
lein ring server
# Or: java -cp "src/clj:src/java:$(lein classpath)" spatial.core
```

The backend runs on `http://localhost:3000`

### 3. Run SwiftUI App
```bash
cd swift-spatial
swift run
```

## API Endpoints

| Endpoint | Description |
|----------|-------------|
| `GET /api/identity` | Identity matrix |
| `GET /api/translate/:x/:y/:z` | Translation matrix |
| `GET /api/rotate-z/:angle` | Z-axis rotation |
| `GET /api/scale/:x/:y/:z` | Scale matrix |
| `GET /api/transform?tx=&ty=&tz=&rx=&ry=&rz=&sx=&sy=&sz=` | Combined transform |
| `GET /api/field?nx=&ny=&cx=&cy=&sigma=` | Scalar field data |
| `GET /api/grid/animated?nx=&ny=&t=&amp=&freq=` | Animated grid vertices |

## Project Structure

```
clojure-swift-ui/
├── SPEC.md                    # Design spec
├── project.clj                # Clojure project
├── src/
│   ├── fortran/
│   │   └── spatial.f90        # Fortran compute library
│   ├── clj/
│   │   └── spatial/
│   │       └── core.clj       # Clojure API server
│   └── java/
│       └── spatial/
│           └── SpatialNative.java  # JNA bindings
└── swift-spatial/
    └── Sources/
        ├── App/               # SwiftUI app entry
        ├── Views/             # UI views
        ├── Models/            # ViewModels
        ├── Metal/             # GPU shaders
        └── Networking/        # API client
```

## Features

- **Spatial Transforms**: Matrix operations computed in Fortran
- **Scalar Fields**: Gaussian field generation
- **Animated Grids**: Real-time wave animations via Metal
- **Live API**: Clojure REPL-driven development