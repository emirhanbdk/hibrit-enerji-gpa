%% PARAMETRELER - PV/Rüzgar/Batarya Hibrit Sistem
% Bu dosya tüm sabit değerleri tanımlar. 
% objectiveFunction ve gpa_ana dosyaları buradan değerleri okur.

%% --- KARAR DEĞİŞKEN SINIRLARI (Eşitlik 16) ---
NPV_max  = 100;   % Maksimum PV panel sayısı
NWT_max  = 20;    % Maksimum rüzgar türbini sayısı
NBat_max = 100;   % Maksimum batarya sayısı

%% --- PV PANEL PARAMETRELERİ (Eşitlik 1, 2) ---
Pr_PV   = 0.305;    % Bir panelin nominal gücü (kW)
eta_PV  = 0.90;     % Panel verimi
G_ref   = 1000;     % Referans güneş ışınımı (W/m^2)
beta_pv = -3.7e-3;  % Sıcaklık katsayısı (1/°C)
NOCT    = 45;       % Nominal çalışma hücre sıcaklığı (°C)
T_ref   = 25;       % Referans sıcaklık (°C)

%% --- RÜZGAR TÜRBİNİ PARAMETRELERİ (Eşitlik 3) ---
Pr_WT = 1;     % Türbin nominal gücü (kW)
Vin   = 2.5;   % Cut-in rüzgar hızı (m/s)
Vr    = 11;    % Nominal rüzgar hızı (m/s)
Vout  = 13;    % Cut-out rüzgar hızı (m/s)

%% --- BATARYA PARAMETRELERİ (Eşitlik 4-9) ---
C_Bat   = 1.35;    % Tek batarya kapasitesi (kWh)
V_Bat   = 12;      % Tek batarya gerilimi (V)
V_Bus   = 48;      % DC bus gerilimi (V)
Nbats   = V_Bus / V_Bat;  % Seri bağlı batarya sayısı = 4 (Eşitlik 8)
DOD     = 0.80;    % Deşarj derinliği
sigma_bat = 0.0002;  % Saatlik öz-deşarj oranı
eta_ch  = 0.85;    % Şarj verimi
% Deşarj verimi = 1 (slaytta belirtildi, ihmal)

%% --- İNVERTER ---
eta_inv = 0.95;    % İnverter verimi

%% --- MALİYET PARAMETRELERİ ($) ---
C_cap_PV  = 270;    % PV panel birim ilk yatırım maliyeti
C_cap_WT  = 3200;   % Rüzgar türbini birim ilk yatırım maliyeti
C_cap_BT  = 130;    % Batarya birim ilk yatırım maliyeti
C_cap_INV = 1500;   % İnverter ilk yatırım maliyeti

% Yıllık bakım maliyetleri (slayta göre)
C_mtc_PV = 0.01 * C_cap_PV;   % PV: yatırımın %1'i
C_mtc_WT = 0.03 * C_cap_WT;   % WT: yatırımın %3'ü
C_mtc_BT = 0.01 * C_cap_BT;   % Batarya: yatırımın %1'i

%% --- PROJE ÖMRÜ ve EKONOMİK PARAMETRELER ---
n_lifetime = 20;   % Proje ömrü (yıl)
BatLife    = 10;   % Batarya ömrü (yıl)
i_rate     = 0.05; % Yıllık iskonto (faiz) oranı

%% --- LPSP KISITI (Eşitlik 19) ---
LPSP_max = 0.05;   % Maksimum izin verilen LPSP (%5)

%% --- SAATLİK GİRDİ VERİLERİ (24 saat) ---
% Saatlik yük talebi (kW)
PLoad = [0.8, 0.8, 0.8, 0.8, 1.0, 1.5, 2.0, 2.0, 2.0, 2.0, 2.0, 2.0, ...
         1.8, 1.6, 1.8, 2.0, 1.8, 1.6, 1.2, 1.0, 0.8, 0.8, 0.8, 0.8];

% Saatlik rüzgar hızı (m/s)
V = [4.5, 4.4, 4.3, 4.2, 4.4, 4.6, 5.0, 5.5, 6.0, 5.8, 5.6, 5.4, ...
     4.6, 4.2, 3.8, 4.0, 4.4, 4.8, 5.2, 5.4, 5.6, 5.8, 6.0, 5.9];

% Saatlik güneş ışınımı (W/m^2)
G_t = [0, 0, 0, 0, 50, 100, 200, 400, 600, 700, 800, 800, ...
       700, 600, 400, 200, 100, 50, 0, 0, 0, 0, 0, 0];

% Saatlik ortam sıcaklığı (°C)
Tamb = [24.7, 24.5, 24.3, 24.4, 24.5, 26.5, 27.5, 28.0, 28.5, 28.8, 29.0, 29.7, ...
        29.8, 30.0, 29.8, 29.5, 29.0, 27.7, 26.5, 24.8, 25.0, 24.8, 24.6, 24.8];