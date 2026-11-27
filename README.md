# Hibrit Enerji Sistemi Boyutlandırma (Gradient Pelican Algoritması)

English: Sizing of an off-grid PV / wind / battery system with the Gradient Pelican
Algorithm in MATLAB. Minimum net present cost under LPSP ≤ 5% and a daily battery energy
balance. Result: 25 PV, 1 wind turbine, 49 batteries, NPC ≈ $25,483, COE ≈ $0.166/kWh.
Documentation is in Turkish.

Şebekeden bağımsız bir PV / rüzgâr / batarya sisteminde kaç panel, kaç türbin ve kaç
batarya gerektiğini, enerji arzı güvenilirliğinden ödün vermeden en düşük maliyetle
buluyorum. Optimizasyon için Pelikan Optimizasyon Algoritması'na yerel gradyan adımı
ekledim ve MATLAB'da yazdım.

Sistem modeli ve denklemler Güç Sistemleri Optimizasyonu dersindeki hibrit sistem
boyutlandırma çalışmasına dayanıyor. Koddaki denklem numaraları o kaynağı gösteriyor.

## Problem

- Karar değişkenleri: PV panel sayısı (1–100), rüzgâr türbini sayısı (1–20), batarya
  sayısı (1–100)
- Amaç: 20 yıllık net bugünkü maliyeti (NPC) en aza indirmek. İlk yatırım, 10. yılda
  batarya ve inverter yenilemesi ve yıllık bakımın bugünkü değeri (%5 iskonto) dahil.
- Kısıtlar: Yük karşılanamama olasılığı (LPSP) en fazla %5 olmalı ve batarya günü
  başladığı doluluğun altında bitirmemeli. Bu koşulları sağlamayan çözümlere ceza
  uyguluyorum.
- Girdi: 24 saatlik yük, rüzgâr hızı, güneş ışınımı ve ortam sıcaklığı profilleri

<p>
<img src="sonuclar/profil_yuk.png" width="32%">
<img src="sonuclar/profil_ruzgar.png" width="32%">
<img src="sonuclar/profil_isinim_sicaklik.png" width="32%">
</p>

## Algoritma

Her iterasyonda her pelikan için üç adım çalışıyor. Her adımda yalnızca daha iyi sonuç
veren konum kabul ediliyor.

1. Av yaklaşımı (keşif): Rastgele üretilen bir hedefe göre konum güncelleniyor.
2. Gradyan adımı: Amaç fonksiyonunun sonlu farklarla hesaplanan gradyanı yönünde küçük
   bir adım atılıyor.
3. Kanat çırpma (yerel arama): Mevcut konumun çevresinde, iterasyon ilerledikçe daralan
   bir yarıçapta arama yapılıyor.

30 pelikan ve 100 iterasyonla, sonuçların tutarlılığını görmek için 20 kez bağımsız
çalıştırdım. `rng(42)` ile sonuçlar tekrarlanabilir.

## Sonuçlar

| Büyüklük | Değer |
| :--- | :--- |
| PV panel sayısı | 25 |
| Rüzgâr türbini sayısı | 1 |
| Batarya sayısı | 49 |
| Net bugünkü maliyet (NPC) | 25 483 $ |
| Birim enerji maliyeti (COE) | 0,166 $/kWh |
| 20 çalıştırmada standart sapma | 0 $ |

Yirmi çalıştırmanın hepsi aynı çözüme ulaştı. Sonucu doğrulamak için 200 000 tamsayı
kombinasyonun tamamını ayrıca taradım; en iyi çözüm aynı çıktı.

<img src="sonuclar/yakinsama_tum.png" width="60%">

Çalıştırmaların konsol çıktısı: [`sonuclar/cikti.txt`](sonuclar/cikti.txt)

## Dosyalar

| Dosya | İçerik |
| :--- | :--- |
| `gpa_ana.m` | Ana betik: GPA, çoklu çalıştırma, istatistikler, COE hesabı ve grafikler |
| `objectiveFunction.m` | PV ve rüzgâr üretimi, batarya simülasyonu, LPSP kontrolü ve NPC hesabı |
| `parametreler.m` | Bileşen, maliyet ve ekonomik parametreler, saatlik girdi profilleri |
| `profil_grafikleri.m` | Girdi profillerinin grafikleri |
| `sonuclar/` | Grafikler ve konsol çıktısı |

## Çalıştırma

MATLAB R2020a veya üzeri gerekiyor (`exportgraphics` için). Klasöre geçtikten sonra:

```matlab
profil_grafikleri   % girdi profilleri
gpa_ana             % optimizasyon (20 çalıştırma)
```

Grafikler `sonuclar/` klasörüne kaydediliyor.

## Varsayımlar

- Yıllık tüketimi tek bir temsilî günü 365 ile çarparak hesapladım. Mevsimsel değişim
  modelde yok.
- Batarya deşarj verimini 1 kabul ettim.
- Batarya sayısının seri dizi sayısının (48 V / 12 V = 4) katı olmasını zorunlu tutmadım.
- Batarya simülasyonu günün ilk saatinde %50 dolulukla başlıyor. Temsilî gün her gün
  tekrarlandığı için bataryanın günü bu seviyenin altında bitirmesine izin vermiyorum.
- LPSP'yi inverter girişindeki talep (yük / inverter verimi) üzerinden hesaplıyorum.
- Yenilenen bataryalar eskilerle aynı anda çalışmadığı için batarya bakımını tek set
  üzerinden hesaplıyorum.

## Lisans

MIT, bkz. [LICENSE](LICENSE).
