function maliyet = objectiveFunction(x)
% OBJECTIVEFUNCTION  PV/Rüzgar/Batarya hibrit sistemi için maliyet (NPC) hesaplar.
%
% GİRDİ:
%   x : 1x3 vektör → [N_PV, N_WT, N_Bat]
%       (kesirli gelirse round() ile tamsayıya çevrilir)
%
% ÇIKTI:
%   maliyet : LPSP <= 0.05 ve batarya günü başladığı doluluğun altında
%             bitirmiyorsa NPC değeri ($); aksi hâlde 1e6 ($ - büyük ceza)

    %% 0) Parametreleri yükle
    parametreler;   % Tüm sabitleri (Pr_PV, Vin, PLoad, ... ) workspace'e getirir
    
    %% 1) Aday çözümü oku ve tamsayıya yuvarla
    NPV  = round(x(1));   % PV panel sayısı
    NWT  = round(x(2));   % Rüzgar türbini sayısı
    NBat = round(x(3));   % Batarya sayısı
    
    T = length(PLoad);    % Simülasyon süresi (24 saat)
    
    %% 2) PV ÜRETİMİ — Denklem 1 ve 2
    % Hücre sıcaklığı (Denklem 2)
    T_cell = Tamb + ((NOCT - 20) / 1000) .* G_t;
    
    % PV güç çıkışı (Denklem 1) - saatlik vektör (kW)
    PPV = NPV * Pr_PV * eta_PV .* (G_t / G_ref) .* (1 + beta_pv * (T_cell - T_ref));
    
    %% 3) RÜZGAR TÜRBİNİ ÜRETİMİ — Denklem 3
    PWT = zeros(1, T);
    for t = 1:T
        if V(t) < Vin || V(t) >= Vout
            PWT(t) = 0;                                       % Türbin kapalı
        elseif V(t) >= Vin && V(t) < Vr
            PWT(t) = Pr_WT * (V(t)^3 - Vin^3) / (Vr^3 - Vin^3); % Kübik bölge
        else  % Vr <= V(t) < Vout
            PWT(t) = Pr_WT;                                   % Nominal güç
        end
    end
    PWT = PWT * NWT;   % Toplam türbin gücü (kW)
    
    %% 4) BATARYA KAPASİTE SINIRLARI — Denklem 7, 9
    C_NO     = (NBat / Nbats) * C_Bat;     % Nominal kapasite (kWh) - Denklem 7
    EBat_min = (1 - DOD) * C_NO;           % Minimum enerji (kWh) - Denklem 9
    EBat_max = C_NO;                       % Maksimum enerji = nominal kapasite
    
    %% 5) BATARYA SİMÜLASYONU + LPS HESAPLAMA — Denklem 4, 5, 18
    EBat    = zeros(1, T);
    LPS     = zeros(1, T);
    EBat_baslangic = 0.5 * C_NO;   % Başlangıçta batarya %50 dolu
    EBat_onceki = EBat_baslangic;

    % Not: Döngü 1. saatten başlar; böylece 24 saatlik profilin tamamı
    % enerji dengesine ve LPS hesabına dahil edilir.
    for t = 1:T
        uretim = PPV(t) + PWT(t);          % t anındaki toplam üretim (kW)
        talep  = PLoad(t) / eta_inv;       % İnverter kayıpları sonrası net talep

        if uretim > talep
            % ŞARJ DURUMU - Denklem 4
            EBat(t) = EBat_onceki*(1-sigma_bat) + (uretim - talep) * eta_ch;
        else
            % DEŞARJ DURUMU - Denklem 5
            EBat(t) = EBat_onceki*(1-sigma_bat) - (talep - uretim);

            % Karşılanamayan enerji - Denklem 18
            LPS(t) = max(0, talep - uretim - (EBat_onceki - EBat_min));
        end

        % Batarya enerji sınırlarını uygula - Denklem 6
        EBat(t) = max(EBat_min, min(EBat(t), EBat_max));
        EBat_onceki = EBat(t);
    end
    
    %% 6) LPSP HESAPLAMA — Denklem 17
    % LPS, inverter girişindeki talep (PLoad/eta_inv) üzerinden hesaplandığı için
    % payda da aynı büyüklükte alınır.
    LPSP = sum(LPS) / sum(PLoad / eta_inv);

    %% 7) KISIT KONTROLLERİ
    % LPSP kısıtı — Denklem 19
    if LPSP > LPSP_max
        maliyet = 1e6;   % CEZA: bu çözüm güvenilir değil
        return;
    end

    % Enerji dengesi: temsilî gün her gün tekrarlandığından batarya günü
    % başladığı doluluğun altında bitiremez; aksi hâlde başlangıç şarjı
    % "bedava enerji" gibi kullanılmış olur ve ertesi günler LPSP'yi aşar.
    if EBat(T) < EBat_baslangic
        maliyet = 1e6;   % CEZA: sürdürülebilir değil
        return;
    end
    
    %% 8) NPC HESAPLAMA — Denklem 10, 11, 12, 13
    % İlk yatırım maliyeti (Denklem 11)
    C_cap = NPV*C_cap_PV + NWT*C_cap_WT + NBat*C_cap_BT + C_cap_INV;
    
    % Yenileme maliyeti (Denklem 12) - batarya ve inverter 10 yılda bir yenilenir
    C_rpl = (NBat*C_cap_BT + C_cap_INV) * (1 / (1 + i_rate)^10);
    
    % Bakım maliyeti (Denklem 13) - 20 yıllık yıllık bakımın bugünkü değeri.
    % Yenilenen bataryalar aynı anda çalışmadığı için batarya bakımı tek set
    % üzerinden hesaplanır.
    PWF   = ((1 + i_rate)^n_lifetime - 1) / (i_rate * (1 + i_rate)^n_lifetime);
    C_mtc = (NPV*C_mtc_PV + NWT*C_mtc_WT + NBat*C_mtc_BT) * PWF;
    
    % Toplam NPC (Denklem 10)
    NPC = C_cap + C_rpl + C_mtc;
    
    %% 9) Maliyet olarak NPC'yi döndür
    maliyet = NPC;
end