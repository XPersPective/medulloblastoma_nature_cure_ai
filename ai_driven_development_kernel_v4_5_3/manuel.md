# ADDK MASTER KULLANICI KILAVUZU

Bu kılavuz, ADDK (AI-Driven Development Kernel) sistemini nasıl ateşleyeceğinizi (Boot), sıfırdan veya mevcut bir projede nasıl ayağa kaldıracağınızı, tüm operasyonel akışları ve kriz anlarında sisteme nasıl müdahale edeceğinizi adım adım açıklar.

**ADDK Nedir?** ADDK bir uygulama değil, bir **LLM çalışma çekirdeği / prompt tabanlı işletim anayasasıdır**. Amacı kod yazmak değil, **kod yazdırma sürecini protokole bağlamaktır**. Bütün korumalar LLM'in davranışsal uyumuna dayanır, matematiksel veya donanımsal bir parser içermez.

## 🚀 0. HIZLI BAŞLANGIÇ (QUICK START)
ADDK sistemini kullanmak çok basittir. Aşağıdaki adımları takip ederek hemen başlayabilirsiniz:

**Adım 1: Yapay Zekayı Başlatma (Boot)**
Yeni bir yapay zeka oturumu açtığınızda (yeni bir chat başlattığınızda), sisteme **sadece projedeki `run.md` dosyasını** gösterin.
`run.md` dosyası, yapay zekaya bir ADDK Çekirdeği gibi davranmasını emredecek ve sistemi ayağa kaldıracaktır. Sistem otomatik olarak `.addk/references/` klasörünü kendiliğinden tarayacak ve hazır hale gelecektir.

*(Not: `AI_CONTEXT.md` dosyası sadece ADDK framework'ünün kendisini geliştirmek isteyen geliştiriciler içindir, kendi projelerinizi geliştirirken bu dosyaya ihtiyacınız yoktur).*

**ÖNEMLİ NOT (Yapay Zeka Asistanları ve Sesli Komut Kullanımı İçin):**
Eğer Cursor, Antigravity, Cline gibi yetenekli ve terminal komutu koşturabilen bir AI Asistanı kullanıyorsanız (özellikle sesli komutlarla çalışıyorsanız), hiçbir şeye elinizi sürmenize gerek yoktur. Sadece hedefinizi sesli/yazılı olarak söyleyin. Gelişmiş yapay zeka asistanınız, arka planda (size hissettirmeden) terminali kendi açacak, JSON dosyalarını kendi oluşturacak, `addk-validate.js` komutunu koşup kendi hatalarını kendi düzeltecektir. Asistanınız sadece insani onay gereken (Örn: "Mimariyi çizdim, uygulayayım mı?") yerlerde size seslenecektir. ADDK bu "Tool-Empowered Agent" otonomisi için tasarlanmıştır.

**Adım 2: Görev Verme (RAW_INPUT)**
Sistem "Aktif" mesajını verdikten sonra, doğal dilde görevinizi verebilirsiniz.
*Basit bir girdi örneği:*
> "Login sayfasına Beni Hatırla butonu ekle."

*Karmaşık (Kısıtlamalı) bir girdi örneği:*
> "[DOMAINS: Auth, UI] Login sayfasına Beni Hatırla ekle. [ISTISNALAR: CSS dosyalarına dokunma, sadece inline style kullan]"

**Adım 3: Dış Kaynak ve Referans Kullanımı**
Görevi yaparken özel bir formata (örneğin bir API JSON şemasına veya başka bir projenin rehberine) uyulmasını istiyorsanız:
1. O dosyayı bilgisayarınızdaki `.addk/references/` klasörünün içine kopyalayın. Sistem başlarken bu klasörü otomatik olarak tarar ve içindeki belgeleri otonom olarak okuyup referans kabul eder.
2. Eğer `.addk/references/` dışında, özel olarak anlık bir dosya göstermek isterseniz, görevin yanına dosya yolunu yazmanız yeterlidir:
> "Login sayfasını tasarla, format olarak `.addk/references/ornek_login.json` dosyasını baz al."

**Adım 4: Versiyon ve Güncellemeler**
ADDK versiyon güncellemelerini `package.json` üzerinden (Single Source of Truth) takip eder. Mimaride yeni bir değişiklik yapılırsa sistem `AI_CONTEXT.md` özet dosyasını kendiliğinden güncelleyecektir.

---

## ⚡ 1. SİSTEMİ ATEŞLEME (BOOT) VE ORTAM KURULUMU

### 1.1 Ön Koşullar
* **Git:** Hedef projede Git sürüm kontrolü kurulu olmalıdır. ADDK, geçici dallar üzerinde çalışarak ana dalınızı korur. Git yoksa sistem otomatik olarak `git init` çalıştırır, ancak bunun için `git config user.name` ve `git config user.email` ayarları yapılmış olmalıdır.
* **Terminal Erişimi:** LLM'in terminal komutları çalıştırabilmesi gerekir (test koşma, git işlemleri vb.).

### 1.1.b Yeni Bir Projeye ADDK Kurulumu (Kullanıcı / Tüketici İçin)
ADDK motorunu yepyeni bir projeye kurmak için, sadece **`release/`** klasörünün altındaki en son versiyon klasörünün (Örn: `ai_driven_development_kernel_v4_5_0`) içindekileri kopyalayıp yeni projenize yapıştırın. Bu klasör, `.git` veya test dosyaları gibi geliştirme çöplerinden arındırılmış saf motor dosyalarını içerir. Artık eski sistemdeki gibi klasörleri ayıklamanıza gerek yoktur.

### 1.1.c Yeni Versiyon Derlemek ve Yayınlamak (Geliştirici İçin)
Eğer ADDK'nin kendi kaynak kodlarında (`src/` veya `manuel.md` vb.) bir değişiklik yaptıysanız ve bu yeni sürümü dağıtmak istiyorsanız:
1. Kök dizindeki `package.json` dosyasında yer alan `"version"` numarasını güncelleyin.
2. Terminalden `npm run build` komutunu çalıştırın.
3. Sistem otonom olarak `release/` altına yeni versiyonunuzun adıyla (Örn: `ai_driven_development_kernel_v5_0_0`) yepyeni ve tertemiz bir paket çıkaracaktır. Dağıtımı sadece bu yeni klasör üzerinden yapın.

### 1.2 Kök Dizin ve Klasör Yapısı
```text
ai-driven-development-kernel/
├── src/
│   ├── bin/                                (CLI Çalıştırıcıları - addk-validate.js vs)
│   ├── capabilities/                       (Yetenek Şablonları)
│   ├── constitution/                       (LLM Anayasaları ve Promptlar)
│   │   ├── directive-node.md               (Düşünsel Anayasa)
│   │   ├── execution-node.md               (Fiziksel İcra Anayasası)
│   │   └── glossary.md                     (Kavram Sözlüğü)
│   └── core/                               (Çekirdek İş Mantığı - Validation Engine, Kurallar)
├── tests/                                  (Birim ve Entegrasyon Testleri)
├── run.md                                  (Yapay Zekaya Verilecek Başlatıcı Sinyal Dosyası)
└── manuel.md                               (Bu Kılavuz Dosyası)
```

### 1.3 Başlatma Protokolü (Boot Sequence)
Yapay zeka ile yeni bir seans açın. `run.md` dosyasının içeriğini sohbete yapıştırın. Yapay zeka, `src/` klasöründeki yönergeleri yükleyecek ve yapılandırılmış (structured) moda geçecektir.

### 1.4 Çekirdekten Güvenli Çıkış: `addk_exit`
Sohbet satırına `addk_exit` yazın. Sistem otonom kısıtlamaları askıya alacak ve standart asistan moduna dönecektir.

---

## 🏁 2. SİSTEMİ AYAĞA KALDIRMA SENARYOLARI

* **Sıfır Projede Başlamak:** Sistem bekleme moduna geçer. İlk iş emrinizi `[RAW_INPUT]` etiketiyle verin.
* **Mevcut Bir Projeye Dahil Olmak:** `ENVIRONMENTAL_SCAN` otomatik tetiklenir. Bağımlılık dosyaları taranır. `.gitignore` kurallarına uyulur. `CONTEXT_MAP` oluşturulur ve projenin `project_hash` değeri kaydedilir. *(Not: Composite hash karşılaştırmasını manuel yapmak için terminalde `git rev-parse HEAD:` ve bağımlılık dosyaları için `sha256sum dosya_adi` komutlarını çalıştırıp çıktıları birleştirebilirsiniz).*
  - **CONTEXT_MAP İptal (Invalidation) Kuralları:** `project_hash` değiştiğinde (yeni paket), kök dizine yeni klasör eklendiğinde, `.gitignore` güncellendiğinde veya dosya değişim sayısı "Mutlak > 100 dosya" VEYA "Göreli > toplam dosya sayısının %5'i" (hangisi daha küçükse o geçerlidir) eşiğini aştığında `CONTEXT_MAP` "stale" (bayat) kabul edilir ve yeniden tarama önerilir. Manuel tetiklemek için `[FORCE_CONTEXT_SCAN: true]` kullanabilirsiniz.
* **Kapasite Kontrolleri (Capacity Check):** Proje çok büyükse (örn: hedeflenen dosya sayısı > 200, tahmini adım > 500 veya etkilenecek LOC > 10000), sistem sizi "Görevi bölelim mi?" diyerek uyarır.

---

## 🛠️ 2.1 KOMUT REFERANSI VE GİRDİ FORMATLARI

Sisteme yön vereceğiniz temel komutların listesi:

* **`[RAW_INPUT]`**: Yeni bir iş emrini sisteme sokar. İçinde `[ANA_AKIS]` ve opsiyonel `[ISTISNALAR]` barındırmalıdır. Yalnızca bekleme modunda veya `ESCALATION` sonrasında kabul edilir.
* **`[PATCH_DATA]`**: Sistem `VALIDATION_HOLD` veya `BREAKPOINT` nedeniyle durduğunda verilen yama verisidir. İdeal olarak JSON formatındadır, ancak düz metin olarak verilirse sistem bunu algılayıp JSON'a çevirir ve "EVET/HAYIR/DÜZELT" şeklinde zorunlu onayınızı ister.
* **`addk_exit`**: Güvenli çıkış komutudur. Sistemin deterministik kısıtlamalarını kapatır, temp branch'i commit atarak (veya çöpe atarak) ana branch'e döner ve standart asistan davranışına geçer.

---

## 🧠 2.2 KAPASİTE PLANLAMASI VE TOKEN BÜTÇESİ

ADDK, LLM bağlam penceresi (context window) sınırlarına duyarlıdır.

* **Bifurcation Limitleri:** 
  - 1-50 dosya: `bifurcation_limit` = 1 (Tavsiye edilen)
  - 51-150 dosya: `bifurcation_limit` = 2-3
  - 151-300+ dosya: Manuel BIFURCATION veya projenin parçalara ayrılması zorunludur.
* **Context Window Tahmini (Token Hesabı):**
  - Formül: `(Dosya_sayısı * Ort_Satır * 10) + (CHRONO_adımı * 150) + Artifact_yükü`
  - Bu formül sonucu mevcut model limitinin %80'ine ulaştığında sistem `BIFURCATION` talep eder.
* **RE-ACTION Bütçesi:**
  - **Alt Düğüm (Per sub-node):** Her alt düğüm için maksimum 2 deneme ile hard-coded olarak sınırlıdır.
  - **Ana Düğüm (Master/Global):** Toplam bütçe `(bifurcation_limit * [MAX_RE_ACTION]) + 3` olarak hesaplanır. Limit aşılırsa `VALIDATION_HOLD` tetiklenir.

---

## ⚙️ 3. YAPILANDIRMA PARAMETRELERİ

`RAW_INPUT` içinde opsiyonel etiketlerle sistemin davranışını özelleştirebilirsiniz:

| Etiket | Varsayılan | Açıklama |
|--------|-----------|----------|
| `[BIFURCATION_LIMIT: N]` | 1 | Bölünme derinlik sınırı |
| `[MAX_RE_ACTION: N]` | 2 | RE-ACTION sayacı limiti |
| `[MAX_RETRY: N]` | 3 | Self-Healing deneme sınırı |
| `[TEST_TIMEOUT: Ns]` | 300 | Terminal test zaman aşımı (saniye) |
| `[DEFAULT_CRISIS_ACTION: X]` | WAIT | Kriz varsayılanı: `WAIT`, `ROLLBACK`, `RETRY`, veya `MERGE` |
| `[CODING_STANDARD: name]` | auto-detect | Hedef kodlama standardı (`airbnb`, `google`, `pep8`, `dartfmt` vb.) |
| `[DOMAINS: Auth, UI...]` | auto-detect | Mimari karmaşıklık alanları |
| `[TEMPLATE_MATCH_THRESHOLD: N]` | 80 | Şablon semantik eşleşme eşiği (%) |

---

## 📊 4. OPERASYONEL OLAY AKIŞLARI (WORKFLOWS)

### SENARYO A: TEKİL DİREKTİF AKIŞI (Doğrusal Döngü)

```text
[GELİŞTİRİCİ: RAW_INPUT]
          │
          ▼
╔══════════════════════════════════════════════════════════════════╗
║ 1. DİREKTİF DÜĞÜMÜ (Düşünsel Katman - Zorunlu JSON Formatı)      ║
║ ├─ TRIGGER: Girdiyi alır, MANIFEST oluşturur.                    ║
║ ├─ ACTION: Karmaşıklığı skorlar, BLUEPRINT ve CHECKPOINT yapar.  ║
║ ├─ VERIFY: 4 Kalite kapısından geçirir (GATE A-B-C-D).           ║
║ └─ OUTPUT: CONTRACT mühürler, onayınızı bekler.                  ║
╚═════════╦════════════════════════════════════════════════════════╝
          │
          ▼ (ONAY sonrası: ═══ EXECUTION NODE ACTIVATED ═══)
  [DIRECTIVE_ARTIFACT.json]
          │
          ▼
╔══════════════════════════════════════════════════════════════════╗
║ 2. İCRA DÜĞÜMÜ (Fiziksel Üretim Katmanı)                         ║
║ ├─ TRIGGER: Hash doğrular (composite hash), temp branch açar.    ║
║ ├─ ACTION: Canonical path denetimi ile sadece hedeflere yazar.   ║
║ └─ VERIFY: Terminal testini koşturur. Başarısızlıkta Evidence.   ║
╚═════════╦════════════════════════════════════════════════════════╝
          │
          ▼ (Başarı → ana dala merge test → branch silinir)
[EXECUTION_ARTIFACT.json + METRICS] (Başarı Makbuzu)
```

---

## 🛑 5. KRİZ SENARYOLARI VE MÜDAHALE PROTOKOLLERİ

Sistem riskli anlarda kendini kilitler ve `PATCH_DATA` JSON verisini (veya dönüştürülmek üzere düz metni) bekler. ⚠️ **Düz metin verildiğinde sistem bunu JSON'a dönüştürüp sizden EVET/HAYIR/DÜZELT onayı alır. Bu adım güvenlik için atlanamaz.**

### Temel Krizler
* **VALIDATION_HOLD:** Kalite kapılarından geçilemezse tetiklenir. `PATCH_DATA` ile çözüldükten sonra doğrulamalar tekrar çalışır (sayaç sıfırlanmaz).
* **BREAKPOINT:** Hata ayıklama (`Self-Healing`) esnasında stack trace eksikse (zayıf kanıt) veya `max_retry` deneme başarısız olursa tetiklenir.
* **ESCALATION:** Çalışırken yeni bir istekte bulunursanız tetiklenir. `ROLLBACK` edebilir, yarım kodları `MERGE` yapabilir veya yeni talimatı bekleyebilirsiniz.
* **MERGE CONFLICT:** İcra bitiminde ana dala `merge` yaparken çakışma çıkarsa sistem `BREAKPOINT` verir ve sizden `MERGE_RESOLVE` aksiyonlu patch bekler.

### Kriz Yönetimi: Eşzamanlı İstek (Concurrent Request) Çakışmaları
Eğer sistem işlem yaparken (özellikle uzun süren Execution veya Verify aşamalarında) kullanıcı araya girip yeni bir talimat veya mesaj atarsa:
1. **Directive STATE 4 (OUTPUT) aşamasındayken:** Yeni girdi "Beklemede" sırasına alınır, önce mevcut ONAY sürecinin tamamlanması istenir.
2. **Execution STATE 2 veya 3 aşamasındayken:** Girdi bir `ESCALATION` sinyali olarak kabul edilir. İcra derhal durdurulur (`HALT`), mevcut durum `.addk/escalations/` dizinine tag'lenerek kaydedilir ve yeni girdi üzerinden kriz kararı (ROLLBACK, MERGE, vb.) alınır.

### Git Krizleri ve Çökme Kurtarma (Crash Recovery)
Git merge esnasında donanımsal bir sorun, elektrik kesintisi veya ağır bir conflict nedeniyle sistem *Detached HEAD* durumuna düşerse veya kilitlenirse:
1. Proje kökündeki `.addk/git-recovery/` klasöründeki son log dosyasını okuyun.
2. İşlemi manuel olarak temizlemek için sırasıyla şu komutları çalıştırın:
   - `git merge --abort`
   - `git checkout [PRIMARY_BRANCH]`
   - `git branch -D addk-temp-exec-[id]`
3. Kaldığınız yeri belirlemek için `.addk/checkpoints/` dizinindeki son `SESSION_MANIFEST` dosyasını sisteme vererek seansı güvenle yeniden başlatın.

### REVERSE_SYNC ve Paket Yönetimi Örnek Senaryosu
Diyelim ki sistem çalışırken bir teste takıldı ve `npm install lodash` yapması gerektiğine karar verdi.
1. İcra düğümü, doğrudan `package.json` dosyasını DEĞİŞTİRMEZ (yetkisi yoktur). Kurulumu bellekte veya temp branch'te bağımlılık dosyasını düzenlemeden yapar.
2. Direktif Düğümüne bir `REVERSE_SYNC` göndererek "Ben lodash kurmak istiyorum" der.
3. Direktif Düğümü güvenlik testini yapar, kabul ederse **yeni bir mimari plan** (`DIRECTIVE_ARTIFACT`) üretir ve bu kez `package.json` dosyasını `target_files` listesine ekler.
4. İcra Düğümü ancak bu yeni onaylı planı aldıktan sonra `package.json` dosyasını gerçekte günceller.

### Git Güvenlik Protokolü (Pre-Commit Hook Bypass TIER)
Git hook'ları hata verirse:
* **TIER 1:** Lint veya whitespace ise otonom düzelterek tekrar dener.
* **TIER 2:** Secret (şifre/anahtar) tespitiyse doğrudan HALT ve sizden patch bekler.
* **TIER 3 (Son Çare):** Sadece `[BYPASS_REASON]` etiketini kullanarak açık izin verirseniz `--no-verify` çalıştırır.

---

## 📦 6. ŞABLON KÜTÜPHANESİ

Başarıyla tamamlanan görevler `src/capabilities/templates/` dizinine kaydedilir.
Sistem, `RAW_INPUT` hedeflerini Jaccard benzerliği ve domain analizi ile mevcut şablonlarla eşleştirir. Eşleşme **%95+** ise doğrudan, **%75-95** ise uyarı ile önerilir.

---

## 🧠 7. BAĞLAM YÖNETİMİ VE ÇOKLU SEANS KURTARMA

LLM bağlam penceresi dolmasını engellemek için sistem "Checkpoint" mekanizması kullanır.

* **Otomatik Checkpoint:** Her bölünme veya önemli durumda sistem bir `CHECKPOINT` objesi oluşturur. Bu obje hem 500 karakterlik özet içerir hem de Git Diff referansları barındırır. Temp branch silindiğinde diff referansının kaybolmaması için, ilgili commit'e `addk-checkpoint-<id>` şeklinde kalıcı bir Git tag'i atılır. `CHECKPOINT` ve `SESSION_MANIFEST` dosyaları proje kökünde `.addk/checkpoints/` klasörüne kaydedilir.
* **Çoklu Seans (Session Resumption):** Seans koptuğunda veya yeni güne başlarken, önceki seansın `SESSION_MANIFEST.json` belgesini sisteme verin. Sistem gerekli `CHECKPOINT`, `CONTEXT_MAP` ve diğer artifact'leri sırayla yüklemenizi isteyecek ve kaldığınız state üzerinden tam olarak çalışmaya devam edecektir.

---

## 🤖 8. LLM'İN SUBJEKTİF KARARLARI (İNSAN DENETİMİ GEREKEN ALANLAR)

ADDK kuralları ne kadar sıkı olursa olsun, bazı kararlar doğası gereği yapay zekanın yorumuna dayalıdır (best-effort determinism). Aşağıdaki durumlarda nihai kontrol her zaman geliştiricidedir:

| Görev                          | LLM'in Yorumu                                                                     | İnsan Kontrolü (Risk Azaltma)                                        |
| --------------------------------| -----------------------------------------------------------------------------------| ----------------------------------------------------------------------|
| Karmaşıklık Skorlaması         | Dosya ve Domain (Auth, UI vb.) sayısını tahmin etme                               | `[DOMAINS]` etiketi ile baştan net ipucu verebilirsiniz.             |
| Template Eşleşmesi             | Jaccard benzerliği ve anlamsal eşleşme skoru üretme                               | `[TEMPLATE_MATCH_THRESHOLD]` (Örn: 90) ile eşiği artırabilirsiniz.   |
| Topolojik Sıralama (CHRONO)    | Bağımlılık ağacını (`DEPENDENCY_GRAPH`) Kahn algoritması ile sıralama             | İcra başlamadan önce size onaylattırılır.                            |
| Kanıt Zinciri (Evidence Chain) | Stack trace'in hatayı çözmek için yeterli (strong/weak) olup olmadığını yorumlama | Kurallar gereği "satır numarası ve dosya yoksa weak'tir" (objektif). |
| Kapasite Tahminleri            | Değişecek tahmini LOC veya adım sayısını kestirme                                 | Uyarıyı gördüğünüzde planı gözden geçirip görevi bölebilirsiniz.     |
---

## ??? EK A: ARTIFACT REFERANS KILAVUZU (TEMA ARTIFACT'LARI)

ADDK sistemi belirli yap�land�r�lm�� JSON belgeleri (Artifact'ler) �zerinden haberle�ir. Kullan�c�lar�n bu yap�lar� bilmesi hata ay�klamay� ve sisteme m�dahale etmeyi kolayla�t�r�r.

### 1. MANIFEST
**Kullan�m Amac�:** �lk kullan�c�n�n girdi�i [RAW_INPUT] emrinin sisteme dahil edilen, s�n�rlar� ve kapsam� �izilen ilk s�zle�mesidir.
**��erik:** manifest_id, scope (hedefler, k�s�tlamalar, domainler), ve config (bifurcation limitleri vb.) bar�nd�r�r.
**Kullan�c� Sorumlulu�u:** Sadece okur. ADDK'nin niyetinizi do�ru anlad���ndan emin olursunuz.

### 2. BLUEPRINT
**Kullan�m Amac�:** Mimari taslak. Hedeflenecek dosyalar ve bunlar�n aras�ndaki ba��ml�l�k grafi�i (Dependency Graph) ��kar�l�r.
**��erik:** rchitecture_decisions (tasar�m kararlar�), dependency_graph (A dosyas� B dosyas�na ba�l�d�r gibi).
**�zel Do�rulama (Custom Rule):** C001: Cycle Detection kural� �al���r. A -> B -> C -> A gibi sonsuz d�ng�ler engellenir.

### 3. CONTRACT
**Kullan�m Amac�:** Blueprint �zerinden �retilmi� nihai taahh�tname. �cra d���m� (Execution Node) sadece bu Contract'� referans alarak �al��maya ba�lar.
**��erik:** promises (taahh�tler), udget (kullan�lacak i�lem b�t�esi) ve signatures bar�nd�r�r.

### 4. DIRECTIVE_ARTIFACT
**Kullan�m Amac�:** �cra i�in gerekli, ad�m ad�m emirler dizisi (Fiziksel �cra).
**��erik:** 
- 	arget_files: De�i�tirilecek, eklenecek, silinecek dosyalar listesi. (Sadece Workspace i�i izne tabidir).
- chrono: Hangi ad�m�n �nce �al��aca��n� g�steren s�ral� i� ad�mlar� (Ad�m 1, Ad�m 2...).
**�zel Do�rulama (Custom Rule):** 
- C002: Path Canonicalization (Zararl� dizin okumalar�n�, ../ sald�r�lar�n� engeller).
- C003: Topological Sort (Zaman ad�mlar�n�n lineer ve artan olmas�n� denetler).

### 5. ESCALATION_SIGNAL
**Kullan�m Amac�:** Kriz, sistem ��kmesi veya kullan�c�n�n m�dahale etmesi gereken durumlarda olu�turulan alarm verisidir.
**��erik:** escalation_id, eason (Kriz nedeni), 	imestamp ve en �nemlisi sistemin o anki tam haf�zas� olan state_snapshot.
**Kullan�c� Sorumlulu�u:** E�er sistem ESCALATION_SIGNAL verirse, kullan�c�dan PATCH_DATA (Hata giderme veya Y�nlendirme) verisi girmesi beklenir.
