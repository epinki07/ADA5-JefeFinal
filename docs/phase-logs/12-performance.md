# Phase 12 — Mobile responsiveness

Starting commit `b02167f`. The owner reported slow interaction and a catalog
connection error on the physical iPhone. The LAN endpoint returned HTTP 200
from the Mac in 8–14 ms. The phone could not reach the same endpoint from
Safari. One public Supabase image took about six seconds to return from the Mac.

The work covers login animation repainting and navigation, catalog loading and
search, photo previews, sale list rendering, and sales database
round trips. Live inventory and writes remain server-authoritative.

## Changes

- Start the catalog transition when Firebase finishes signing in. The Rive bear
  still receives its success trigger, and its repaints are isolated.
- Retain the last successful catalog during a refresh or a refresh error.
  Combine duplicate refresh requests and reuse normalized search names and
  categories. Reuse successful form-category reads until a manual refresh.
- Display bundled previews for known seed photos while the configured image
  loads. All ten preview files match the backend's WebPs byte for byte.
- Build visible sales rows on demand and update the total from the changed
  quantity. Returning from an inventory-changing sale refreshes the catalog.
- Lock all stock rows for one sale in a single, ordered query and use a slice
  for sales history. Keep Hibernate SQL logging off for normal PostgreSQL use.

## Verification

- All 15 Flutter tests and 20 Spring Boot tests passed. Static analysis
  completed with informational Material-library deprecation notices.
- The optimized Spring Boot build and original service returned identical
  ten-product PostgreSQL catalogs. Seven warm loopback reads per service
  returned in roughly 3–11 ms. A rejected two-item PostgreSQL sale returned
  409 and left stock unchanged.
- The signed iOS Profile build includes all ten previews and was installed on
  the iPhone. A Release build stopped when the host AOT generator exited
  with signal 9. The optimized web demo also built successfully.
- The iPhone and Mac are on different networks. The owner deferred the
  network change, so a live catalog check on the phone remains pending.
