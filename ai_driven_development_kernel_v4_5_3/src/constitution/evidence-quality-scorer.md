# Evidence Quality Scorer (Diagnostic Data Validation)

ADDK'nın self-healing (kendi kendini onarma) kararlarını almak için kullandığı `evidence_quality_score` algoritmasının detayları.

## Scoring Logic

```python
def calculate_evidence_score(evidence_chain):
    score = 0
    
    # 1. Stack Trace Mevcudiyeti (Max: 40)
    if evidence_chain.get("stack_trace_file"):
        score += 40
    
    # 2. Hatalı Satır Netliği (Max: 30)
    if evidence_chain.get("line_number") is not None:
        score += 30
        
    # 3. Beklenen vs Gerçekleşen (Max: 30)
    expected_vs_actual = evidence_chain.get("expected_vs_actual")
    if expected_vs_actual and len(expected_vs_actual.strip()) > 10:
        # Mesaj yeterince açıklayıcı mı? (Basit bir uzunluk ve içerik kontrolü)
        if "timeout" in expected_vs_actual.lower() and score < 70:
            # Timeout genelde external faktörlere bağlıdır, skoru düşür.
            score += 10
        else:
            score += 30

    return min(score, 100)
```

## Thresholds & Actions

| Score Range | Classification | Action |
|-------------|----------------|--------|
| **70 - 100** | STRONG | Doğrudan self-healing denenir. Hata spesifiktir ve otomatik çözülme ihtimali yüksektir. `SLOT_RETRY_COUNTER` artırılır ve STATE 2'ye dönülür. |
| **40 - 69** | MEDIUM | Genellikle tek bir retry hakkı tanınır veya diagnostic loglar üzerinden LLM context enrichment istenir. |
| **0 - 39** | WEAK | `BREAKPOINT` tetiklenir. Hata çok geneldir (örn. "Segmentation fault", "Timeout", "Network Error"). Otonom denemeler durdurulur ve geliştiriciden `PATCH_DATA` beklenir. |

## Yorumlama Kuralları

- **Stack Trace:** Mutlaka hata kaynağını gösteren dosya yolunu içermelidir. Framework içinden gelen generic hatalar (örn. `node_modules/` veya `internal/timers.js`) "weak" kabul edilmelidir, meğerki proje kaynak dosyası ile net bir bağ (caller) kurulabilsin.
- **Beklenen vs Gerçekleşen:** "Test failed" gibi jenerik ifadeler 0 puan alır. "Expected 5, received undefined" gibi spesifik diff'ler tam puan alır.
