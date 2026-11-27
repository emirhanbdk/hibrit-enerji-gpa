<!-- English summary -->
> **Hybrid PV / wind / battery system sizing with the Gradient Pelican Algorithm (MATLAB).**
> Finds the number of PV panels, wind turbines and batteries that minimises net present cost
> under a loss-of-power-supply-probability limit (LPSP ≤ 5%) and a daily battery energy
> balance. Over 20 independent runs the algorithm converges to the same solution, which
> matches an exhaustive search: 25 PV, 1 WT, 49 batteries, NPC ≈ $25,483,
> COE ≈ $0.166/kWh. *Documentation below is in Turkish.*

---

# Hibrit Enerji Sistemi Boyutlandırma — Gradient Pelican Algoritması

Bu çalışma, şebekeden bağımsız bir PV / rüzgâr / batarya sisteminin bileşen sayılarını,
enerji arzı güvenilirliği kısıtı altında en düşük maliyetle belirlemeyi amaçlar. Optimizasyon
için Pelikan Optimizasyon Algoritması'na yerel gradyan adımı eklenmiş bir sürüm
(Gradient Pelican Algorithm, GPA) MATLAB'da uygulanmıştır.

Sistem modeli ve denklemler, Güç Sistemleri Optimizasyonu dersi kapsamında verilen
hibrit sistem boyutlandırma çalışmasına dayanır; kod içindeki denklem numaraları bu
kaynağa atıftır.

## Problem tanımı

- **Karar değişkenleri:** PV panel sayısı (1–100), rüzgâr türbini sayısı (1–20),
  batarya sayısı (1–100)
- **Amaç fonksiyonu:** 20 yıllık net bugünkü maliyet (NPC): ilk yatırım, 10. yılda
  batarya ve inverter yenilemesi, yıllık bakımın bugünkü değeri (%5 iskonto oranı)
- **Kısıtlar:** Yük karşılanamama olasılığı LPSP ≤ %5 ve batarya günü başladığı
  doluluğun altında bitiremez (kısıtı ihlal eden çözümlere ceza uygulanır)
- **Girdi:** 24 saatlik yük, rüzgâr hızı, güneş ışınımı ve ortam sıcaklığı profilleri

<p>
<img src="sonuclar/profil_yuk.png" width="32%">
<img src="sonuclar/profil_ruzgar.png" width="32%">
<img src="sonuclar/profil_isinim_sicaklik.png" width="32%">
</p>

## Algoritma

Her iterasyonda her pelikan için üç adım uygulanır ve her adımda yalnızca daha iyi sonuç
veren konum kabul edilir:

1. **Av yaklaşımı (keşif):** Rastgele üretilen bir hedefe göre konum güncellenir.
2. **Gradyan adımı:** Amaç fonksiyonunun sonlu farklarla hesaplanan gradyanı yönünde
   küçük bir adım atılır.
3. **Kanat çırpma (yerel arama):** Mevcut konum çevresinde, iterasyon ilerledikçe daralan
   bir yarıçapta arama yapılır.

Algoritma 30 pelikan ve 100 iterasyonla, istatistiksel değerlendirme için 20 kez
bağımsız olarak çalıştırılmıştır (`rng(42)` ile tekrarlanabilir).

## Sonuçlar

| Büyüklük | Değer |
| :--- | :--- |
| PV panel sayısı | 25 |
| Rüzgâr türbini sayısı | 1 |
| Batarya sayısı | 49 |
| Net bugünkü maliyet (NPC) | 25 483 $ |
| Birim enerji maliyeti (COE) | 0,166 $/kWh |
| 20 çalıştırmada standart sapma | 0 $ |

Yirmi çalıştırmanın tamamı aynı çözüme ulaşmıştır. Sonuç, karar değişkenlerinin
200 000 tamsayı kombinasyonunun tamamı taranarak bulunan global en iyi çözümle aynıdır.

<img src="sonuclar/yakinsama_tum.png" width="60%">

Çalıştırmalara ait ayrıntılı konsol çıktısı: [`sonuclar/cikti.txt`](sonuclar/cikti.txt)

## Dosyalar

| Dosya | İçerik |
| :--- | :--- |
| `gpa_ana.m` | Ana betik: GPA, çoklu çalıştırma, istatistikler, COE hesabı ve grafikler |
| `objectiveFunction.m` | PV ve rüzgâr üretimi, batarya simülasyonu, LPSP kontrolü ve NPC hesabı |
| `parametreler.m` | Bileşen, maliyet ve ekonomik parametreler ile saatlik girdi profilleri |
| `profil_grafikleri.m` | Girdi profillerinin grafikleri |
| `sonuclar/` | Üretilen grafikler ve konsol çıktısı |

## Çalıştırma

MATLAB R2020a veya üzeri gerekir (`exportgraphics`). Depo klasörüne geçtikten sonra:

```matlab
profil_grafikleri   % girdi profilleri
gpa_ana             % optimizasyon (20 çalıştırma)
```

Grafikler `sonuclar/` klasörüne kaydedilir.

## Varsayımlar ve sınırlamalar

- Yıllık enerji tüketimi, tek bir temsilî günün 365 ile çarpılmasıyla hesaplanmıştır;
  mevsimsel değişim modellenmemiştir.
- Batarya deşarj verimi 1 kabul edilmiştir.
- Batarya sayısının seri dizi sayısının (48 V / 12 V = 4) katı olması zorunlu tutulmamıştır.
- Batarya simülasyonu günün ilk saatinden başlar; başlangıç doluluk oranı %50'dir.
  Temsilî gün her gün tekrarlandığı için bataryanın günü bu seviyenin altında bitirmesine
  izin verilmez.
- LPSP, inverter girişindeki talep (yük / inverter verimi) üzerinden hesaplanır.
- Yenilenen bataryalar eski setle aynı anda çalışmadığından batarya bakımı tek set
  üzerinden hesaplanır.

## Lisans

MIT — bkz. [LICENSE](LICENSE).
