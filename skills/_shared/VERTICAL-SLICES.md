# Vertical Slices (Tracer Bullets)

Break work into **tracer bullet** slices. Each slice is a thin vertical cut through ALL integration layers end-to-end, NOT a horizontal slice of one layer.

## Rules

- Each slice delivers a narrow but COMPLETE path through every layer (schema, API, UI, tests)
- A completed slice is demoable or verifiable on its own
- Prefer many thin slices over few thick ones
- Slices may be independent or have blocking relationships — maximize parallelism

## Anti-pattern: horizontal slices

DO NOT batch all work at one layer, then all work at the next layer. Instead, cut thin end-to-end paths one at a time. Each slice responds to what you learned from the previous one.

```
WRONG (horizontal):
  Layer 1: schema1, schema2, schema3
  Layer 2: api1, api2, api3
  Layer 3: ui1, ui2, ui3

RIGHT (vertical):
  Slice 1: schema1 → api1 → ui1
  Slice 2: schema2 → api2 → ui2
  Slice 3: schema3 → api3 → ui3
```
