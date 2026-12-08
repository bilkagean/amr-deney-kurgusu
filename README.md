# AMR deney kurgusu: R ile yeniden analiz

Avrupa (EARS-Net / ECDC ATLAS) ve dünya (WHO GLASS) antimikrobiyal direnç verisi üzerinde, istatistikçi rehberlerine göre baştan kurulan deney kurgusu ve R analizi.

**Deney kurgusu:** [DENEY-KURGUSU.md](DENEY-KURGUSU.md) — tek kaynak (çalışma sırası, veri rolleri, hipotezler, K1–K12, körlük beyanı, kilit).

## Klasörler (R kılavuzu düzeni)
| Klasör | İçerik |
|---|---|
| `rehberler/` | Esas rehberler (01, 02) ve eşlikçi belgeler (03–05) |
| `notlar/` | Tartışma notları, kararlar, adım kayıtları |
| `00-onkayit/` | Kilitlenecek ön kayıt (`on_kayit.md`, SHA-256, `renv.lock`) |
| `data/raw/` | Ham dosyalar, salt okunur; git'te yalnız `SHA256SUMS.txt` |
| `data/external/` | EUCAST listesi, geçiş yılları, COVID göstergesi, metaveri |
| `data/derived/` | Temizlenmiş analiz tabloları |
| `R/` | Ortak fonksiyonlar |
| `scripts/` | Aşama betikleri (01_temizlik.R … 10_rapor.R) |
| `output/` | Tablolar, şekiller, model nesneleri, `sapmalar.md` |

Çalışma kuralları: [CLAUDE.md](CLAUDE.md).
