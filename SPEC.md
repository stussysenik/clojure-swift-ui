# Clojure-Fortran-SwiftUI Spatial Computing Platform

## Problem Statement
How might we build a SaaS platform where Clojure drives verified high-performance Fortran/Ada computations through a spatial, animated SwiftUI interface on Apple platforms?

## Recommended Direction

**Architecture:** Clojure (JVM) backend exposes REST/GraphQL API → calls Fortran/Ada shared libraries via JNA → SwiftUI frontend renders spatial UI with Metal-accelerated animations.

**Core Insight:** Clojure's REPL-driven development + functional data pipelines pairs well with Fortran's numerical performance. Ada/SPARK provides formal verification for safety-critical compute paths. SwiftUI with Metal gives you the spatial/animated UI layer.

### Why This Combo?
- **Clojure:** Live coding, data transformation pipelines, excellent interop with native libs
- **Fortran:** Still the king of numerical computing, massive legacy scientific code
- **Ada/SPARK:** Formal verification for correctness guarantees on critical paths
- **SwiftUI + Metal:** Native Apple platform, spatial UI primitives, hardware-accelerated rendering

### Key Integration Points
1. **Clojure → Fortran:** Use JNA (Java Native Access) to call Fortran .dylib/.so from Clojure
2. **Fortran → Ada:** SPARK subset of Ada for verified critical subroutines
3. **SwiftUI ← Clojure:** JSON API drives state → SwiftUI renders spatial components
4. **Animation:** Metal shaders via SwiftUI's `MTKView` for GPU-accelerated spatial effects

## Key Assumptions to Validate
- [ ] Fortran code can be compiled to `.dylib` and called reliably from JVM
- [ ] Ada/SPARK toolchain produces linkable binaries for macOS
- [ ] Latency between Clojure API and SwiftUI is acceptable for interactive use
- [ ] Metal shaders can be driven by external (Clojure-sourced) state

## MVP Scope
1. **Backend:** Clojure HTTP server with JNA binding to sample Fortran routine
2. **Compute Layer:** Simple Fortran numerical function (matrix ops) exposed via JNA
3. **Frontend:** SwiftUI app displaying spatial UI with data from Clojure API
4. **Animation:** Basic Metal-accelerated visualization connected to API state

## Not Doing (and Why)
- Full Ada/SPARK integration (too complex for v1, just use Fortran first)
- Real-time streaming (polling is fine for MVP)
- Complex topology visualization (start with simple spatial layout)
- Multi-user/auth (single-user local demo first)

## Open Questions
- Which Fortran compiler on macOS? (GFortran via Homebrew is easiest)
- How to structure the JNA bindings elegantly in Clojure?
- What spatial UI patterns actually make sense for this architecture?