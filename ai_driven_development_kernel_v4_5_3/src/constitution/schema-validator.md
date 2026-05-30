# Schema Validation Rules & Enforcement

## Runtime Validation Flow

```text
TRIGGER (Raw Input / Artifact)
  ↓
Parse to JSON
  ↓
Validate against addk-schema.yaml
  ├─ JSON Schema validation (Ajv, jsonschema, etc.)
  └─ Custom validation rules (see below)
  ↓
If valid → Proceed to ACTION
If invalid → HALT, output schema errors
```

## Custom Validation Rules

### Rule 1: No Circular REVERSE_SYNC Dependencies
```text
Constraint: depends_on_previous_sync must not create cycles
───────────────────────────────────────────────────────────

Scenario (INVALID):
  REVERSE_SYNC A:
    depends_on_previous_sync: B
  
  REVERSE_SYNC B:
    depends_on_previous_sync: A  ← CYCLE!

Detection:
  DFS(reverse_sync.depends_on_previous_sync) → cycle detected
  Error: "Circular dependency: A → B → A"
  
Action: HALT, wait for PATCH_DATA
```

### Rule 2: target_files Path Canonicalization
```text
Constraint: All paths must be canonical (no traversal, symlinks, unc, absolute)
─────────────────────────────────────────────────────────────

Valid:
  - src/main.js
  - lib/utils/helpers.js
  - config/database.json

Invalid:
  - ../../../etc/passwd      ← traversal
  - /etc/passwd              ← absolute
  - src/../../root.txt       ← traversal
  - ~/config.js              ← home expansion
  - /symlink/target          ← symlink
  - C:\Windows\System32      ← absolute (Windows)
  - \\UNC\share              ← UNC (Windows)

Implementation:
  for each path in target_files:
    canonical = normalize(path)
    if canonical != path:
      ERROR: "Path not canonical: {path}"
    if canonical.contains(".."):
      ERROR: "Traversal detected: {path}"
    if realpath(canonical).not_in(workspace):
      ERROR: "Path outside workspace: {path}"
```

### Rule 3: CHRONO Topological Sort Validation
```text
Constraint: chrono array must be valid topological ordering
─────────────────────────────────────────────────────────

Given DEPENDENCY_GRAPH with edges:
  Auth → DB
  DB → UI

Valid CHRONO:
  [Auth, DB, UI]
  [Auth, UI, DB]  ← NO! (UI before DB, but DB → UI)

Invalid CHRONO:
  [UI, DB, Auth]  ← NO! (violates Auth → DB → UI order)

Validation:
  1. Build dependency graph from CHRONO
  2. Topological sort (Kahn algorithm)
  3. Compare with provided CHRONO
  4. If different: ERROR "CHRONO violates dependencies"
```

## Validation Execution Points

| Stage | Validator | Trigger |
|-------|-----------|---------|
| **TRIGGER** | JSON Schema | Raw input received / Artifact loaded |
| **ACTION** | Custom rules | BLUEPRINT generation |
| **VERIFY** | Gates A-D | Before OUTPUT |
| **OUTPUT** | Contract | Before ONAY request |
| **EXECUTION TRIGGER** | artifact-validator | DIRECTIVE_ARTIFACT loaded |

## Error Codes

```yaml
SCHEMA_ERRORS:
  E001: "Field required: {field}"
  E002: "Type mismatch: {field}, expected {type}"
  E003: "Enum value invalid: {field}, allowed {values}"
  E004: "Pattern mismatch: {field}, pattern {regex}"

CUSTOM_ERRORS:
  C001: "Circular dependency: {chain}"
  C002: "Path not canonical: {path}"
  C003: "CHRONO violates topological order"
  C004: "Manifest incomplete: missing {fields}"
```
