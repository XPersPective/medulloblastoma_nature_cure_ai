# Security Gates & Validation

ADDK'nın üretim ortamında kod enjekte ederken uyması gereken katı güvenlik kuralları.

## GATE A (Compliance) - Secret Detection

Tüm `BLUEPRINT` ve `DIRECTIVE_ARTIFACT` hedefleri oluşturulmadan önce statik bir güvenlik analizinden geçer.

### Hardcoded Secret Patterns (Yasaklılar)

Regex benzeri algoritmalar ile statik analiz yapılır. Aşağıdaki pattern'lere uyan hiçbir string kaynak kodun (source code) içine yazılamaz. Sadece `.env.example` veya CI/CD yapılandırma dosyalarına (placeholder olarak) yazılabilir.

- `(?i)(api_key|apikey|secret|token|password|auth|credential)[\s:=]+['"][a-zA-Z0-9_\-\.]{15,}['"]`
- `AKIA[0-9A-Z]{16}` (AWS Access Key ID)
- `ghp_[a-zA-Z0-9]{36}` (GitHub Personal Access Token)
- `xox[baprs]-[0-9]{10,13}-[a-zA-Z0-9]{24}` (Slack Token)
- `-----BEGIN PRIVATE KEY-----` (RSA/SSH Private Keys)

### Environment Variable Whitelist

`MANIFEST.config.environment_variable_whitelist` içinde tanımlanan değişken adları dışındaki çevresel değişkenler (env vars) projeye dahil edilemez (güvenlik bypass riskini önlemek için).

Örnek yapılandırma:
```json
"environment_variable_whitelist": {
  "allowed": ["PORT", "NODE_ENV", "DB_HOST", "API_URL"],
  "forbidden_patterns": ["^AWS_.*", ".*_SECRET$", ".*_PASSWORD$"]
}
```

### Yaptırım (Enforcement)
Eğer GATE A bu kurallardan birinin ihlalini tespit ederse:
1. `transaction_state` anında `REJECTED` olur.
2. `VALIDATION_HOLD` tetiklenir.
3. Hata mesajında açıkça ihlal edilen Kural (Örn: "Hardcoded secret detected: AWS Access Key") yazılır.
4. Geliştiriciden secret'ı `process.env` (veya ilgili dilin env karşılığı) ile değiştiren bir `PATCH_DATA` beklenir.
