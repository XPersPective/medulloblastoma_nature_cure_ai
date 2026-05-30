# Context Window & Token Monitoring

ADDK'nın uzun süreli çalışmalarda LLM bağlam penceresini (Context Window) koruması için gereken `estimateTokens` algoritmasının ve hafıza yönetim kurallarının detayı.

## Token Estimation Algorithm

```javascript
function estimateTokens(artifacts) {
  // Basit heuristic: 1 Karakter ≈ 0.25 Token (veya 1 Kelime ≈ 1.3 Token)
  // Daha güvenli yaklaşım için ortalama token çarpanı 0.3 alınır.
  
  let totalChars = 0;
  
  for (const artifact of artifacts) {
    if (typeof artifact === 'string') {
      totalChars += artifact.length;
    } else if (typeof artifact === 'object') {
      totalChars += JSON.stringify(artifact).length;
    }
  }
  
  // Güvenlik payı ekle (%10)
  return Math.ceil(totalChars * 0.3 * 1.1);
}
```

## Kapasite Yönetimi Kuralları

1. **Thresholds (Limitler):**
   - `< %50 Model Limiti`: Güvenli (SAFE). Standart akış devam eder.
   - `%50 - %75 Model Limiti`: Uyarı (WARNING). Master Node, gereksiz logları ve eski `STATE_SNAPSHOT`'ları bellekten temizler. Yeni bir `CHECKPOINT` oluşturulup `SESSION_MANIFEST` güncellenir.
   - `> %75 Model Limiti`: Kritik (CRITICAL). Zorunlu `BIFURCATION` tetiklenir. Master Node işlemi durdurur, görevi Sub-Node'lara böler ve state'i sıfırlar.
   - `> %90 Model Limiti`: OOM Engeli (HALT). Sistem "addk_exit" moduna girerek çökmeyi önler.

2. **COMPACT_CONTEXT Mimarisi:**
   - Her `CHECKPOINT` oluşturulduğunda eski raw_input, detaylı test logları ve geçici diff'ler drop edilir. 
   - Yalnızca `MANIFEST`, `DEPENDENCY_GRAPH` ve `CONTRACT` özetleri Context'te tutulur.

## Directive Node Entegrasyonu
Directive Node, `STATE 2 (ACTION)` başlarken şu kontrolü yapmak zorundadır:
Eğer `estimateTokens([manifest, blueprint, ...]) > (model_limit * 0.75)`, o zaman karmaşıklık skoru "LOW" olsa bile `BIFURCATION` tavsiye edilir veya `COMPACT_CONTEXT` oluşturulur.
