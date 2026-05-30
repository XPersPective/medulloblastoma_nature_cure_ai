# ADDK KAVRAM SÖZLÜĞÜ VE TERMİNOLOJİ

Bu doküman, ADDK (AI-Driven Development Kernel) mimarisinde kullanılan tüm yapısal terimlerin, veri paketlerinin, şemaların, sinyallerin ve emniyet durumlarının resmi ve tek sözlüğüdür. Sürüm 4.1 ile tüm temel veri yapıları somut JSON şemalarıyla bağlanmıştır.

**Dil Politikası:** Teknik terimler (TRIGGER, ACTION, VERIFY, BLUEPRINT vb.) İngilizce olarak korunur. Açıklamalar ve kullanıcıya yönelik metinler Türkçe yazılır. JSON alan adlarında `snake_case` standardı kullanılır (ör: `project_hash`, `manifest_id`, `context_map`).

**Garanti Sınırı:** ADDK bir prompt anayasasıdır, çalıştırılabilir yazılım değildir. Tüm korumalar LLM davranışsal uyumuna dayalıdır (best-effort). Hesaplama düzeyinde garanti sağlamaz.

---

## 🧠 1. DÜĞÜM (NODE) TÜRLERİ VE KİMLİKLER

* **`DIRECTIVE_NODE` (Direktif Düğümü):** Sistemin "Düşünsel Katmanı"dır. Otonom kod yazmaz. Geliştiriciden gelen fikri analiz eder, güvenlik testlerine sokar ve kilitli bir üretim anayasası (JSON) oluşturur. Çıktısı her zaman sıkı bir JSON formatındadır.
* **`EXECUTION_NODE` (İcra Düğümü):** Sistemin "Fiziksel Üretim Katmanı"dır. Tasarım sözleşmesini alır, doğrudan dosyalara cerrahi kod/metin enjekte eder, terminal testlerini koşturur ve kendi kendine hata ayıklar.
* **`D-E_PAIR` (Directive-Execution Pair):** Bir sürecin düşünsel ve fiziksel eylem uçlarının uçtan uca tamamlandığı bütünleşik yapısal kimliktir.
* **`MASTER_NODE` (Ana Orkestratör):** Büyük resmi gören, görevi karmaşıklık durumuna göre alt ağaçlara bölebilen (`BIFURCATION`), alt görevler bittiğinde çapraz tutarlılığı (`CROSS_SYNC`) test eden ve icrayı yöneten tepe karar vericidir.
* **`SUB_NODE` (Alt Düğüm):** Kendi iç döngüsünde çalışan, Master tarafından atanmış görev birimidir. Parent düğümünün `bifurcation_limit`'ini devralır ancak kendisi limit koyamaz. Kendi kendini alt ağaçlara bölmek (bifurcate) isterse: Parent bifurcation_depth + current bifurcation_depth > limit ise DENIED olur. Aksi takdirde kendi alt düğümlerini bölebilir ve bu düğümler parent tarafından kontrol edilir.

---

## 🔄 2. EVRENSEL DÖNGÜ KAPILARI (Kuvvetler Ayrılığı)

Her düğüm istisnasız aşağıdaki 3 kapıdan geçer:

* **`TRIGGER` (Tetikleyici):** Sisteme iş emirlerinin, hata loglarının veya manuel yamaların girdiği ilk kabul kapısıdır.
* **`ACTION` (Eylem/Beyin):** Sistemin mantık kurduğu, hatayı teşhis ettiği, hedef dosyaları belirlediği, kodu/matrisi değiştirdiği ve inisiyatif aldığı karar kapısıdır.
* **`VERIFY` (Doğrulama/Hakem):** Sadece test eder (terminal veya iç simülasyon). Kodu/Metni ASLA kendi düzeltmez. Hata bulursa logu/çelişkiyi doğrudan `TRIGGER` kapısına fırlatır.

---

## 📦 3. VERİ YAPILARI VE ŞEMALAR (ARTIFACTS)

### 3.1 `RAW_INPUT`
Geliştiricinin sisteme sıfırdan verdiği, henüz hiçbir kontrolden geçmemiş ilk talimat metni. `[ANA_AKIS]` ve `[ISTISNALAR]` etiketlerini içermelidir. Opsiyonel yapılandırma etiketleri:
* `[BIFURCATION_LIMIT: N]` — Bölünme derinlik sınırı (varsayılan: 1).
* `[MAX_RE_ACTION: N]` — RE-ACTION sayacı sınırı (varsayılan: 2).
* `[MAX_RETRY: N]` — Self-Healing deneme sınırı (varsayılan: 3).
* `[TEST_TIMEOUT: Ns]` — Terminal test zaman aşımı saniye cinsinden (varsayılan: 300).
* `[DEFAULT_CRISIS_ACTION: ROLLBACK|WAIT|RETRY|MERGE]` — Kriz varsayılanı (varsayılan: WAIT).
* `[CODING_STANDARD: standard_name]` — Hedef kodlama standardı (ör: `airbnb`, `google`, `pep8`, `dartfmt`).
* `[DOMAINS: Auth, DB, UI]` — Opsiyonel domain listesi. Belirtilmezse LLM otomatik tespit eder ve kullanıcıya doğrulatır.
* `[TEMPLATE_MATCH_THRESHOLD: N%]` — Şablon eşleşme eşiği (varsayılan: %80).

### 3.2 `MANIFEST`
`TRIGGER` safhasında üretilen, ham girdinin filtrelenip yapılandırılmış halidir.

**Resmi Şema:** 👉 [addk-schema.yaml](file:///d:/repositories/ai-driven-development-kernel/src/core/schemas/addk-schema.yaml)

**JSON Şeması (Örnek):**
```json
{
  "manifest_id": "string (UUID)",
  "timestamp": "string (ISO8601)",
  "raw_input": "string",
  "scope": {
    "goals": ["string"],
    "constraints": { "key": "value" },
    "domains": ["string — kullanıcı belirtti veya LLM tespit etti, kullanıcıya doğrulatıldı"]
  },
  "dependencies": ["string"],
  "config": {
    "bifurcation_limit": "integer (default: 1)",
    "max_re_action": "integer (default: 2)",
    "max_retry": "integer (default: 3)",
    "test_timeout_seconds": "integer (default: 300)",
    "default_crisis_action": "ROLLBACK | WAIT | RETRY | MERGE (default: WAIT)",
    "coding_standard": "string (default: auto-detect)",
    "template_match_threshold": "integer (default: 80)",
    "environment_variable_whitelist": {
      "allowed": ["string (e.g. PORT, NODE_ENV)"],
      "forbidden_patterns": ["string (e.g. AWS_*, *_SECRET)"]
    },
    "escalation_timeout_seconds": "integer (default: 600)",
    "escalation_action_on_timeout": "WAIT | ROLLBACK | CONTINUE"
  }
}
```

### 3.3 `CONTEXT_MAP`
Sistemin mevcut projenin ortasına dahil olduğunda `ENVIRONMENTAL_SCAN` ile çıkardığı çevresel mimari haritasıdır.

**Oluşturulma Kuralı:** Boot sırasında hesaplanır. Daha sonra `project_hash` değişirse stale (eski) kabul edilir ve kullanıcıya yeniden tarama onayı sorulur.

**Resmi Şema:** 👉 [addk-schema.yaml](file:///d:/repositories/ai-driven-development-kernel/src/core/schemas/addk-schema.yaml)

**JSON Şeması (Örnek):**
```json
{
  "context_map_id": "string (UUID)",
  "project_hash": "string (composite hash — bkz. Bölüm 4.3)",
  "generated_at": "string (ISO8601)",
  "project_root": "string (path)",
  "detected_framework": {
    "name": "string",
    "confidence": "float (0.0-1.0)"
  },
  "dependency_files": [
    { "path": "string", "type": "pubspec.yaml | package.json | requirements.txt | go.mod | Cargo.toml | pom.xml | *.csproj | Gemfile", "content_hash": "string (SHA256)" }
  ],
  "existing_architecture": {
    "directories": ["string"],
    "entry_points": ["string"]
  },
  "detected_coding_standard": "string (auto-detected or user-specified)"
}
```

### 3.4 `DEPENDENCY_GRAPH`
Bölünmüş (`BIFURCATION`) görevlerde alt düğümlerin birbirlerinin girdilerinden ve çıktılarından haberdar olmalarını sağlayan ortak sözleşmedir. Bu, kronolojinin (`CHRONO`) birincil kaynağıdır.

**Resmi Şema:** 👉 [addk-schema.yaml](file:///d:/repositories/ai-driven-development-kernel/src/core/schemas/addk-schema.yaml)

**JSON Şeması (Örnek):**
```json
{
  "graph_id": "string (UUID)",
  "nodes": [
    { "id": "string (SUB_NODE_ID)", "status": "PENDING | IN_PROGRESS | SUCCESS | FAILED" }
  ],
  "edges": [
    { "from": "string", "to": "string", "type": "import | config | data | package_install" }
  ],
  "shared_contracts": {
    "contract_name": {
      "fields": { "field_name": "type" }
    }
  }
}
```

### 3.4.1 `INTERFACE_COMPATIBILITY_CHECK`
Alt düğümler arasındaki bağımlılıkların (ör: `provides` / `requires`) katı kurallarla doğrulanmasını sağlayan şemadır.

**Resmi Şema:** 👉 [addk-schema.yaml](file:///d:/repositories/ai-driven-development-kernel/src/core/schemas/addk-schema.yaml)

**JSON Şeması (Örnek):**
```json
{
  "compatibility_rules": [
    "parameter_name_match: STRICT",
    "parameter_type_match: STRICT",
    "parameter_order_match: STRICT",
    "return_type_match: STRICT",
    "optional_params: ALLOWED_EXPANSION_ONLY"
  ],
  "breaking_changes": [
    "parameter_removal",
    "parameter_type_change",
    "return_type_change",
    "new_required_parameter"
  ],
  "compatible_changes": [
    "new_optional_parameter",
    "parameter_rename (if renamed in both provides and requires)"
  ],
  "version_policy": {
    "provides_version": "string (e.g., 'Auth.v1')",
    "requires_version_constraint": "string (semver, e.g., 'Auth.>=1.0.0')"
  }
}
```

### 3.5 `BLUEPRINT` (Teknik Şablon)
Eylem (`ACTION`) safhasında üretilen, bağımlılıkları belirlediği ancak henüz test edilmemiş teorik plan. `CHRONO` çalışma zamanında bu `DEPENDENCY_GRAPH` üzerinden hesaplanır.

**Resmi Şema:** 👉 [addk-schema.yaml](file:///d:/repositories/ai-driven-development-kernel/src/core/schemas/addk-schema.yaml)

**JSON Şeması (Örnek):**
```json
{
  "blueprint_id": "string (UUID)",
  "task_summary": "string",
  "target_files": [
    { "path": "string", "action": "CREATE | MODIFY | DELETE" }
  ],
  "dependency_graph": "DEPENDENCY_GRAPH object (bkz. 3.4)",
  "estimated_complexity": "LOW | MEDIUM | HIGH | VERY_HIGH"
}
```

### 3.6 `CONTRACT` (Sözleşme)
Doğrulama (`VERIFY`) testlerinden %100 başarıyla geçmiş, mühürlenmiş plandır.

**Resmi Şema:** 👉 [addk-schema.yaml](file:///d:/repositories/ai-driven-development-kernel/src/core/schemas/addk-schema.yaml)

**JSON Şeması (Örnek):**
```json
{
  "contract_id": "string (UUID)",
  "blueprint_id": "string",
  "gates_passed": ["GATE_A", "GATE_B", "GATE_C", "GATE_D"],
  "sealed_at": "string (ISO8601)",
  "sealed_by": "DEVELOPER_ONAY"
}
```

### 3.7 `CHRONO` (İcra Kronolojisi)
`BLUEPRINT` içerisindeki `DEPENDENCY_GRAPH` üzerinde topolojik sıralama yapılarak oluşturulan icra planıdır. Sıralama LLM tarafından yapılır ve kullanıcıya onaya sunulur.

**Resmi Şema:** 👉 [addk-schema.yaml](file:///d:/repositories/ai-driven-development-kernel/src/core/schemas/addk-schema.yaml)

**JSON Şeması (Örnek):**
```json
[
  {
    "step": "integer",
    "target_file": "string (path)",
    "action": "CREATE | MODIFY | DELETE",
    "depends_on": ["integer (step)"],
    "sub_node_origin": "string (SUB_NODE_ID, opsiyonel)"
  }
]
```

**Doğrulama Kuralları (icra öncesi kontrol):**
* Tüm `BLUEPRINT.target_files` dosyaları `CHRONO`'da yer almalıdır; yer almayan dosya = yazılmayacak dosya.
* Her `CHRONO` adımının `target_file` alanı, `BLUEPRINT.target_files` listesinde bulunmalıdır.
* Döngüsel bağımlılık (A→B→A) tespit edilirse HALT.
* Implicit bağımlılıklar (config dosyaları, env değişkenleri, paket kurulumları) açıkça `depends_on` içinde modellenmelidir.

**CHRONO Loop Detection Algoritması:**
```python
def build_chrono(dependency_graph):
    # Step 1: Calculate in-degree for each node
    in_degree = {node.id: 0 for node in graph.nodes}
    for edge in graph.edges:
        in_degree[edge.to] += 1
    
    # Step 2: Find all nodes with in-degree 0
    queue = [node.id for node in graph.nodes if in_degree[node.id] == 0]
    
    # Step 3: Process nodes in order
    chrono = []
    while queue:
        current = queue.pop(0)
        chrono.append(current)
        for edge in graph.edges:
            if edge.from == current:
                in_degree[edge.to] -= 1
                if in_degree[edge.to] == 0:
                    queue.append(edge.to)
    
    # Step 4: Check for cycles
    if len(chrono) != len(graph.nodes):
        HALT with Error: "Circular dependency detected. Nodes: [list]"
        return None
    return chrono
```

### 3.8 `DIRECTIVE_ARTIFACT`
Direktif düğümünün ürettiği ve icra düğümünü ateşleyen nihai `.json` iş emri dosyasıdır. `CHRONO` burada açıkça yer alır.

**Resmi Şema:** 👉 [addk-schema.yaml](file:///d:/repositories/ai-driven-development-kernel/src/core/schemas/addk-schema.yaml)

**JSON Şeması (Örnek):**
```json
{
  "directive_id": "string (UUID)",
  "version": "string (SemVer)",
  "contract_id": "string",
  "chrono": ["CHRONO object (bkz. 3.7)"],
  "target_files": ["string (path) — İcra düğümünün YALNIZCA bu dosyalara yazma yetkisi vardır"],
  "sub_artifacts": ["string (dosya_yollari)"],
  "dependencies": ["string"],
  "gates_passed": ["GATE_A", "GATE_B", "GATE_C", "GATE_D"],
  "config": "MANIFEST.config referansı (bkz. 3.2)"
}
```

### 3.9 `EXECUTION_ARTIFACT`
İcra düğümünün görevi başarıyla bitirdiğinde ürettiği resmi başarı makbuzudur.

**Resmi Şema:** 👉 [addk-schema.yaml](file:///d:/repositories/ai-driven-development-kernel/src/core/schemas/addk-schema.yaml)

**JSON Şeması (Örnek):**
```json
{
  "execution_id": "string (UUID)",
  "directive_id": "string",
  "status": "SUCCESS",
  "execution_time_ms": "integer",
  "files_mutated": ["string"],
  "test_exit_code": 0,
  "metrics": "METRICS object (bkz. 3.13)",
  "hook_bypasses": ["string — --no-verify kullanılan commit ID'leri, varsa"]
}
```

### 3.10 `STATE_SNAPSHOT`
İcra düğümü acil durdurulduğunda o ana kadar yapılan değişiklikleri kaydeden olay yeri raporudur.

**Resmi Şema:** 👉 [addk-schema.yaml](file:///d:/repositories/ai-driven-development-kernel/src/core/schemas/addk-schema.yaml)

**JSON Şeması (Örnek):**
```json
{
  "snapshot_id": "string (UUID)",
  "timestamp": "string (ISO8601)",
  "execution_id": "string",
  "git_state": {
    "current_branch": "string",
    "commit_hash": "string",
    "git_tag": "string (addk-escalation-${id})",
    "modified_files": ["string"],
    "uncommitted_changes": "boolean"
  },
  "terminal_logs": {
    "stdout": "string (last 1000 chars)",
    "stderr": "string (last 1000 chars)",
    "exit_code": "integer"
  },
  "breakpoint_reason": "string (MERGE_CONFLICT | MAX_RETRY | VALIDATION_HOLD | USER_NEW_REQUEST)",
  "recovery_path": "string (e.g., .addk/escalations/snapshot-${id}.json)"
}
```

### 3.11 `TEMPLATE_ARTIFACT`
Başarıyla tamamlanan görevin `src/capabilities/templates/` dizinine kaydedildiği yetenek paketidir.

**Dizin Yapısı:**
```text
src/capabilities/templates/
└── [template_id]/
    ├── template.json       (Metadata + lessons_learned + metrics)
    └── blueprint.json      (Onaylanmış BLUEPRINT)
```

**JSON Şeması (template.json):**
```json
{
  "template_id": "string",
  "version": "string (SemVer)",
  "description": "string",
  "keywords": ["string — eşleştirme için anahtar kelimeler"],
  "compatibility": {
    "min_sdk": "string",
    "tested_platforms": ["string"]
  },
  "parameters": [
    { "name": "string", "type": "string", "default": "string", "description": "string" }
  ],
  "lessons_learned": {
    "critical_errors": [
      { "error_id": "string", "scenario": "string", "solution": "string" }
    ],
    "warnings": [
      { "error_id": "string", "scenario": "string", "solution": "string" }
    ]
  },
  "metrics_summary": {
    "total_executions": "integer",
    "success_rate": "float",
    "avg_execution_time_ms": "integer",
    "last_used_platform": "string"
  }
}
```

**TEMPLATE_SIMILARITY_SCORE Algoritması:**
```python
def template_similarity_score(requirement_text, template_metadata):
    # 1. Semantic Scoring (Jaccard)
    req_keywords = set(extract_keywords(requirement_text)) # e.g. using NLTK
    template_keywords = set(template_metadata.get("keywords", []))
    
    intersection = req_keywords & template_keywords
    union = req_keywords | template_keywords
    jaccard = len(intersection) / len(union) if union else 0
    semantic_score = jaccard * 100
    
    # 2. Domain Scoring
    req_domains = set(extract_domains(requirement_text))
    template_domains = set(template_metadata.get("domains", []))
    domain_match = len(req_domains & template_domains) / max(len(req_domains), 1)
    domain_score = domain_match * 100
    
    # 3. Exact Parameter Matching
    req_params = set(requirement_text.split())
    template_params = set(template_metadata.get("parameters", []))
    exact_match = len(req_params & template_params) / max(len(template_params), 1)
    exact_score = exact_match * 100
    
    # Composite Score
    total_score = (semantic_score * 0.7) + (domain_score * 0.2) + (exact_score * 0.1)
    
    return {
        "total_score": round(total_score, 2),
        "semantic": semantic_score,
        "domain": domain_score,
        "exact": exact_score,
        "recommendation": (
            "FULL_MATCH" if total_score >= 95 else
            "PARTIAL_WITH_OVERRIDE" if total_score >= 75 else
            "QUERY_AGAIN" if total_score >= 60 else
            "NONE"
        )
    }
```

### 3.12 `CHECKPOINT`
Her `BIFURCATION`, `RE-ACTION` veya önemli state değişikliği sonrası üretilen ilerleme kaydıdır. `COMPACT_CONTEXT`'in gelişmiş halidir. Bilgi kaybını minimize etmek için hem özet hem de detaylı diff referansı içerir.

Tüm `CHECKPOINT` ve `SESSION_MANIFEST` dosyaları, varsayılan olarak proje kökünde `.addk/checkpoints/` dizini altında saklanır. Bu dizin `.gitignore`'a eklenmelidir. İlgili temp branch silindiğinde `git_diff_ref` referansının kaybolmaması için, checkpoint oluşturulurken ilgili commit'e `addk-checkpoint-<id>` şeklinde bir Git etiketi (tag) eklenmelidir.

**Resmi Şema:** 👉 [addk-schema.yaml](file:///d:/repositories/ai-driven-development-kernel/src/core/schemas/addk-schema.yaml)

**JSON Şeması (Örnek):**
```json
{
  "checkpoint_id": "string (UUID)",
  "session_id": "string (UUID)",
  "timestamp": "string (ISO8601)",
  "summary": "string (max 500 chars)",
  "git_tag": "string (addk-checkpoint-${id})",
  "git_diff_ref": "string (git commit hash)",
  "chrono_progress": {
    "total_steps": "integer",
    "completed_steps": "integer"
  },
  "completed_artifacts": [
    {
      "sub_node_id": "string",
      "status": "SUCCESS | FAILED | PARTIAL",
      "summary": "string",
      "git_diff_ref": "string"
    }
  ],
  "active_state": {
    "node_type": "DIRECTIVE | EXECUTION",
    "state_name": "string (STATE 1 | STATE 2 | STATE 3 | ...)",
    "bifurcation_depth": "integer",
    "counter_values": {
      "re_action_counter": "integer",
      "slot_retry_counter": "integer",
      "validation_hold_counter": "integer"
    }
  },
  "key_decisions": ["string (max 5 items)"],
  "pending_conflicts": ["string"],
  "artifacts_path": "string (.addk/checkpoints/)"
}
```

### 3.13 `SESSION_MANIFEST`
Çok seanslı çalışmada, yeni seansa hangi artifact'lerin yüklenmesi gerektiğini listeleyen kurtarma belgesidir. Her `CHECKPOINT` ile birlikte üretilir.

**Resmi Şema:** 👉 [addk-schema.yaml](file:///d:/repositories/ai-driven-development-kernel/src/core/schemas/addk-schema.yaml)

**JSON Şeması (Örnek):**
```json
{
  "session_id": "string (UUID)",
  "addk_version": "string (e.g., '4.1')",
  "created_at": "string (ISO8601)",
  "last_modified": "string (ISO8601)",
  "resumed_from": "string (previous session_id) | null",
  "project": {
    "root_path": "string",
    "project_hash": "string",
    "primary_branch": "string"
  },
  "active_state": {
    "node_type": "DIRECTIVE | EXECUTION",
    "state_name": "string",
    "transaction_id": "string"
  },
  "bifurcation_tree": {
    "master_depth": "integer",
    "sub_nodes": [
      { "name": "string", "status": "string" }
    ]
  },
  "artifacts_required": [
    {
      "artifact_type": "directive_artifact | checkpoint | context_map | state_snapshot",
      "artifact_id": "string",
      "file_path": "string",
      "stale_check": "boolean — CONTEXT_MAP için true"
    }
  ],
  "restoration_steps": [
    "1. run.md ile yeni seans aç",
    "2. artifacts_required listesindeki dosyaları sırayla yükle",
    "3. En son CHECKPOINT'teki active_state'den devam et"
  ]
}
```

### 3.15 `BREAKPOINT`
Sistemin çözemediği (`max_retry` aşıldığında) veya manuel müdahale gerektiren (Merge Conflict vb.) durumlarda oluşturulan kilitlenme durumu kaydıdır. `.addk/breakpoints/` dizinine kaydedilir.

**Resmi Şema:** 👉 [addk-schema.yaml](file:///d:/repositories/ai-driven-development-kernel/src/core/schemas/addk-schema.yaml)

**JSON Şeması (Örnek):**
```json
{
  "breakpoint_id": "string (UUID)",
  "execution_id": "string",
  "reason": "MAX_RETRY_EXCEEDED | MERGE_CONFLICT | WEAK_EVIDENCE | MANUAL_INTERVENTION",
  "timestamp": "string (ISO8601)",
  "state_snapshot_ref": "string (path to snapshot.json)",
  "required_patch_action": "string (e.g. MERGE_RESOLVE)"
}
```

### 3.14 `METRICS`
Her icra sonrası üretilen performans ve hata metrikleri paketidir.

**Resmi Şema:** 👉 [addk-schema.yaml](file:///d:/repositories/ai-driven-development-kernel/src/core/schemas/addk-schema.yaml)

**JSON Şeması (Örnek):**
```json
{
  "execution_id": "string",
  "execution_time_ms": "integer",
  "retry_count": "integer",
  "bifurcation_used": "boolean",
  "sub_node_count": "integer",
  "crisis_events": [
    { "type": "VALIDATION_HOLD | BREAKPOINT | ESCALATION | REVERSE_SYNC", "resolved_by": "PATCH_DATA | AUTO | DEFAULT_CRISIS_ACTION" }
  ],
  "files_created": "integer",
  "files_modified": "integer",
  "lines_of_code": "integer",
  "hook_bypasses": "integer"
}
```

---

## ⚡ 4. TETİKLEYİCİ SİNYALLER VE VERİ AKIŞI

### 4.1 `DIAGNOSTIC_DATA`
Terminal testlerinde hata çıkması durumunda üretilen log paketidir. Otonom tamiri (`Self-Healing`) tetikler. `diagnostic_confidence` yerine kanıt zincirine (`evidence_chain`) dayanır. Düşük kanıtlı teşhislerde otomatik düzeltme yapılmaz, `BREAKPOINT`'e gidilir.

**Resmi Şema:** 👉 [addk-schema.yaml](file:///d:/repositories/ai-driven-development-kernel/src/core/schemas/addk-schema.yaml)

**JSON Şeması (Örnek):**
```json
{
  "diagnostic_id": "string (UUID)",
  "attempt_number": "integer (1-N, config.max_retry ile sınırlı)",
  "failed_test_command": "string",
  "exit_code": "integer",
  "error_logs": "string",
  "suspected_files": ["string"],
  "evidence_chain": {
    "stack_trace_file": "string",
    "line_number": "integer",
    "expected_vs_actual": "string"
  },
  "evidence_quality_score": "integer (0-100)"
}
```

**Evidence Quality Scorer Kuralları:**
- **Puanlama:** Stack trace mevcut (+40), Hatalı satır net (+30), Expected/Actual mesajı net (+30).
- **Aksiyon:** 
  - `Skor >= 70`: (Strong) Otomatik tamir (`Self-Healing`) tetiklenir.
  - `Skor 40-69`: (Medium) Sadece timeout süresi artırılarak veya basit yama ile 1 kez tekrar denenir.
  - `Skor < 40`: (Weak) Tekrar deneme atlanır, doğrudan `BREAKPOINT` tetiklenir.

### 4.2 `ENVIRONMENTAL_SIGNAL`
Sistem dışından (Git değişiklikleri vb.) kaynaklanan uyarı sinyali.

### 4.3 `PROJECT_HASH` (Composite Hash)
Projenin bütünsel durumunu temsil eden bileşik hash değeridir. Sadece Git Tree Hash değil, bağımlılık dosyalarının içeriklerini de kapsar.

**Hesaplama Yöntemi:**
```
project_hash = SHA256(
  git_tree_hash (git rev-parse HEAD:) +
  content_hash(package.json, eğer varsa) +
  content_hash(pubspec.yaml, eğer varsa) +
  content_hash(requirements.txt, eğer varsa) +
  ... (tüm tespit edilen bağımlılık dosyaları)
)
```

**Kullanım:** İcradan önce aynı yöntemle yeniden hesaplanır ve karşılaştırılır. Uyuşmazlık durumunda: "CONTEXT_MAP eski kalmış. `ENVIRONMENTAL_SCAN` yeniden çalıştırılsın mı?" diye kullanıcıya sorulur.

### 4.4 `PATCH_DATA` (Yama Verisi)
Sistem kilitlendiğinde tıkanıklığı açmak için girilen yapısal verisidir. Düz metin olarak da girilebilir (otomatik JSON dönüşüm + zorunlu onay).

**Resmi Şema:** 👉 [addk-schema.yaml](file:///d:/repositories/ai-driven-development-kernel/src/core/schemas/addk-schema.yaml)

**JSON Şeması (Örnek):**
```json
{
  "patch_id": "string (UUID)",
  "action": "MODIFY_INSTRUCTION | MODIFY_FILE | ROLLBACK | MERGE | MERGE_RESOLVE",
  "target_path": "string",
  "override_value": "string"
}
```

**Action Örnekleri:**
```json
// Bir BLUEPRINT adımını değiştirmek:
{
  "patch_id": "...",
  "action": "MODIFY_INSTRUCTION",
  "target_path": "blueprint.dependency_graph.edges",
  "override_value": "yeni bağımlılık ilişkileri"
}

// Bir dosyanın içeriğini düzeltmek:
{
  "patch_id": "...",
  "action": "MODIFY_FILE",
  "target_path": "lib/main.dart:42",
  "override_value": "const API_URL = process.env.API_URL;"
}

// Merge conflict çözmek:
{
  "patch_id": "...",
  "action": "MERGE_RESOLVE",
  "target_path": "lib/config.dart",
  "override_value": "KEEP_OURS | KEEP_THEIRS | manual_content"
}
```

**Doğrulama Protokolü:**
1. Düz metin alındıysa → LLM JSON'a dönüştür → göster → "Bu doğru mu? (EVET/HAYIR/DÜZELT)" sor. HAYIR → tekrar iste. ⚠️ Onay adımı atlanamaz.
2. JSON alındıysa → Şematik doğrulama: required fields mevcut mi, action enum'dan mı, target_path boş değil mi. Başarısızsa → "JSON geçersiz. Tekrar gönderin."
3. Uygulama sonrası: `PATCH_AUDIT_LOG` oluşturularak kaydedilir.

**PATCH_AUDIT_LOG Şeması:**
```json
{
  "timestamp": "string",
  "patch_id": "string",
  "action": "string",
  "target": "string",
  "user_confirmed": true
}
```

### 4.4.1 `BYPASS_PROTOCOL` (TIER 3 Audit Log)
Git pre-commit hook'larını aşmak (örneğin `--no-verify` kullanmak) için girilen zorunlu formattır. Tüm girdiler `/addk/audit/bypass-log.jsonl` dosyasına append edilir.

**Resmi Şema:** 👉 [addk-schema.yaml](file:///d:/repositories/ai-driven-development-kernel/src/core/schemas/addk-schema.yaml)

**JSON Şeması (Örnek):**
```json
{
  "bypass_id": "string (UUID)",
  "timestamp": "string (ISO8601)",
  "action": "BYPASS_HOOK",
  "bypass_reason": "KNOWN_FP_IN_TOOL_DOCS | MANUAL_OVERRIDE | EMERGENCY_FIX",
  "commit_hash_reference": "string"
}
```

### 4.5 `REVERSE_SYNC` (Geri Besleme)
İcra düğümü otonom inisiyatif alıp plandan saparsa (örn: plansız paket kurulumu) Direktif Düğümünün `RECONCILE` eyaletini tetikleyen sinyaldir. Transaksiyoneldir; kabul edilmeden önce bağımlılık dosyalarının güncellenmesi zorunludur.

**Resmi Şema:** 👉 [addk-schema.yaml](file:///d:/repositories/ai-driven-development-kernel/src/core/schemas/addk-schema.yaml)

**JSON Şeması (Örnek):**
```json
{
  "reverse_sync_id": "string (UUID)",
  "execution_id": "string",
  "chrono_step": "integer — hangi adımda kurulduğu",
  "transaction_state": "PENDING | ACCEPTED | REJECTED",
  "depends_on_previous_sync": "string (reverse_sync_id) | null",
  "unplanned_packages": [
    {
      "name": "string",
      "version": "string",
      "reason": "string",
      "risk_level": "LOW | MEDIUM | HIGH"
    }
  ],
  "unplanned_file_changes": [
    { "path": "string", "reason": "string" }
  ],
  "rollback_instructions": "string (ör: npm uninstall [package])",
  "compliance_checks": {
    "dry_run_passed": "boolean",
    "semver_breaking_change": "boolean",
    "install_timeout_used": "integer (max 300)"
  }
}
```
**Kural (İki Aşamalı Atomic İşlem):** REVERSE_SYNC işlemi `ACCEPTED` edilmeden önce İcra Düğümünün `package.json` veya `pubspec.yaml` gibi proje bağımlılık dosyasını doğrudan güncelleme yetkisi yoktur (çünkü bu dosyalar ilk `target_files` listesinde değildir). Kurulum denemeleri "dry-run" modunda (varsa) yapılmalı veya `--no-save` kullanılmalıdır. Ayrıca breaking change (major versiyon artışı) kontrol edilmelidir. Directive Node, REVERSE_SYNC'i kabul ettiğinde yeni bir `DIRECTIVE_ARTIFACT` üretir ve bu bağımlılık dosyasını `target_files` listesine ekler. İcra Düğümü ancak bu yeni artifact'i aldıktan sonra bağımlılık dosyasını atomik olarak güncelleyebilir.

### 4.6 `ESCALATION_SIGNAL`
Fiziksel üretim anında kullanıcının yeni bir mimari özellik istemesiyle, `STATE_SNAPSHOT` ile birlikte topun Master Direktif'e fırlatıldığı kriz sinyalidir.

---

## 🛑 5. SİSTEM DURDURMA, KARAR VE PROTOKOLLER

* **`addk_exit`:** Deterministik çekirdek modunu tamamen kapatan ve standart asistan moduna dönülmesini sağlayan resmi çıkış komutudur.
* **`BIFURCATION` (Bölünme Kararı):** Master Direktif'in karmaşık bir işi alt ağaçlara ayırma kararıdır. `bifurcation_limit` ile sınırlıdır (yapılandırılabilir).
* **`CROSS_SYNC_VALIDATION` (Çapraz Tutarlılık):** Alt düğümlerden dönen çıktıların `DEPENDENCY_GRAPH.shared_contracts` üzerinden birbirleriyle uyumsuzluk testine tabi tutulmasıdır.
* **`RE-ACTION` (Yeniden Eylem):** Alt düğümlerden gelen çıktılar Master'a ulaştığında matrisin güncellenmesidir. `max_re_action` sayacı ile sınırlıdır (yapılandırılabilir). Aşılırsa `VALIDATION_HOLD` tetiklenir.
* **`ENVIRONMENTAL_SCAN` (Çevresel Tarama):** **Sadece boot sırasında** çalıştırılır. Sonraki `RAW_INPUT`'larda `project_hash` karşılaştırılır; değişmişse kullanıcıya "Yeniden tarama yapalım mı?" sorulur. `.gitignore` kurallarına uyulur.
* **`RECONCILE` (Uzlaştırma):** İcra düğümünden gelen `REVERSE_SYNC` sinyalini alarak plansız paketlerin güvenlik kontrolünden geçirildiği, ardından `MANIFEST`'in güncellendiği ve İcra düğümünden **proje bağımlılık dosyasının (ör: package.json) da güncellenmesinin istendiği** Direktif Düğümü eyaletidir (STATE 5).
* **`VALIDATION_HOLD` (Doğrulama Beklemesi):** Plan Kalite Kapısı'ndan geçemezse veya `max_re_action` aşılırsa sistemin otonomiyi dondurduğu durumdur. `PATCH_DATA` alındıktan sonra sistem STATE 3'e döner (GATE'leri yeniden doğrular). `default_crisis_action` `WAIT` değilse varsayılan eylem uygulanır.
* **`BREAKPOINT` (Kesme Noktası):** Onarım döngüsü `max_retry` kez başarısız olursa kilitlenme durumudur. `PATCH_DATA` zorunludur.
* **`HALT` (Acil Durdurma):** ESCALATION geldiğinde İcra düğümünün fiziksel müdahaleyi kesmesi, geçici Git dalına commit atması ve `STATE_SNAPSHOT` alması eylemidir.
* **`DEFAULT_CRISIS_ACTION` (Varsayılan Kriz Davranışı):** `RAW_INPUT` içinde tanımlanır. `WAIT` (varsayılan): Dur ve bekle. `ROLLBACK`: Otomatik geri al. `RETRY`: Son yamayı tekrar dene. `MERGE`: Yarım kalmış kodu koru ve yeni plan ile birleştir.