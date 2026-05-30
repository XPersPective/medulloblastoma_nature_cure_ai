# Escalation Protocol & Recovery State Machine

Execution Node çalışırken kullanıcı yeni bir komut gönderirse veya donanımsal bir nedenden sistem kesintiye uğrarsa `ESCALATION` tetiklenir ve `STATE_SNAPSHOT` alınır.

## ESCALATION_RECOVERY_DECISION_TREE

Bu karar ağacı, Execution Node'un yarıda kaldığı noktadan (Snapshot) nasıl kurtarılacağını belirler.

```text
1. WHAT was in STATE_SNAPSHOT when ESCALATION occurred?
   ├─ STATE 2, first 10% injected → Easy ROLLBACK recommended
   ├─ STATE 2, >50% injected, compile OK → Consider MERGE_RESOLVE (untested code)
   ├─ STATE 3, tests running → ROLLBACK recommended
   └─ Git conflict state → MERGE_RESOLVE required

2. WHAT does user want to do? (User Input from PATCH_DATA)
   ├─ ACCEPT: Commit partial → git merge --no-ff
   ├─ REJECT: Discard temp branch → git merge --abort && git branch -D
   ├─ MODIFY: Apply patch → Process PATCH_DATA with modifications and RETRY
   └─ WAIT: Pause and await further instructions

3. AFTER decision:
   ├─ If ACCEPT/REJECT: Update CONTEXT_MAP.project_hash
   ├─ Log outcome to `.addk/escalations/`
   ├─ Create NEW SESSION_MANIFEST for recovery
   └─ Transition to new RAW_INPUT (STATE 1) or STATE_RESUME
```

## Atomic Operations (Git Güvenliği)

Escalation esnasında Git'in durumu her zaman bir branch üzerinde izole edilmiştir.
Kurtarma işlemleri aşağıdaki atomik yapılandırmalara uygun olmalıdır:

- **ROLLBACK**: `git merge --abort` (eğer merge sırasında ise), ardından `git checkout [PRIMARY_BRANCH]` ve `git branch -D addk-temp-exec-[id]`.
- **RESUME**: Snapshot verisindeki `commit_hash` checkout edilir, eksik kalan CHRONO adımları devam ettirilir. Yeni bir `ESCALATION_SIGNAL` ile conflict varlığı test edilir.
- **DEPENDENCY SYNC**: REVERSE_SYNC süreçlerinde dependency dosyaları (`package.json` vb.) ve source kodlar ayrı commitler halinde tutulamaz. Eğer Escalation bağımlılık yükleme esnasında yaşandıysa tüm branch ROLLBACK edilmelidir.
