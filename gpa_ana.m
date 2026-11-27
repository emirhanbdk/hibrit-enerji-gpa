%% GPA ANA SCRIPTİ - PV/Rüzgar/Batarya Hibrit Sistemi Optimizasyonu
% Gradient Pelican Algorithm (GPA) ile NPC minimizasyonu
% Aşama 1 (Avı Yakalama) + Gradyan Adımı + Aşama 2 (Kanat Çırpma)

clear
clc

% Tekrarlanabilir sonuçlar için sabit rastgele sayı tohumu
rng(42);

%% 1) ALGORİTMA PARAMETRELERİ
N_pelicans = 30;
MaxIter    = 100;
R          = 0.2;
nVar       = 3;
alpha_grad = 0.01;
h_grad     = 1;

% Çoklu çalıştırma sayısı (istatistiksel analiz için)
NumRuns    = 20;

%% 2) DEĞİŞKEN SINIRLARI
lb = [1, 1, 1];
ub = [100, 20, 100];

%% 3) ÇOKLU ÇALIŞTIRMA İÇİN KAYIT DEĞİŞKENLERİ 
AllRunsBestCost     = zeros(NumRuns, 1);
AllRunsBestPelican  = zeros(NumRuns, nVar);
AllConvergenceCurves = zeros(NumRuns, MaxIter);

% Tüm çalıştırmaların en iyisi
GlobalBestCost    = inf;
GlobalBestPelican = zeros(1, nVar);
GlobalBestRun     = 0;

fprintf('GPA Optimizasyonu Başlıyor - Toplam %d Çalıştırma\n', NumRuns);
fprintf('==========================================\n');

%% 4) ÇOKLU ÇALIŞTIRMA ANA DÖNGÜSÜ 
for run = 1:NumRuns
    
    %% 4.1) Başlangıç popülasyonunu rastgele üret
    Pelicans = zeros(N_pelicans, nVar);
    for i = 1:N_pelicans
        Pelicans(i, :) = lb + (ub - lb) .* rand(1, nVar);
    end
    
    %% 4.2) Başlangıç maliyetleri
    Costs = zeros(N_pelicans, 1);
    for i = 1:N_pelicans
        Costs(i) = objectiveFunction(Pelicans(i, :));
    end
    
    %% 4.3) Başlangıç en iyisi
    [BestCost, BestIdx] = min(Costs);
    BestPelican = Pelicans(BestIdx, :);
    ConvergenceCurve = zeros(MaxIter, 1);
    
    %% 4.4) İTERASYON DÖNGÜSÜ
    for t = 1:MaxIter
        
        Av = lb + (ub - lb) .* rand(1, nVar);
        Cost_Av = objectiveFunction(Av);
        
        for i = 1:N_pelicans
            
            % ============ AŞAMA 1: AVI YAKALAMA ============
            I = randi([1, 2]);
            if Cost_Av < Costs(i)
                X_yeni = Pelicans(i, :) + rand(1, nVar) .* (Av - I * Pelicans(i, :));
            else
                X_yeni = Pelicans(i, :) + rand(1, nVar) .* (Pelicans(i, :) - Av);
            end
            X_yeni = max(X_yeni, lb);
            X_yeni = min(X_yeni, ub);
            
            Cost_yeni = objectiveFunction(X_yeni);
            if Cost_yeni < Costs(i)
                Pelicans(i, :) = X_yeni;
                Costs(i) = Cost_yeni;
            end
            
            % ============ GPA GRADYAN ADIMI ============
            grad = zeros(1, nVar);
            f0 = Costs(i);
            for d = 1:nVar
                X_perturb = Pelicans(i, :);
                X_perturb(d) = X_perturb(d) + h_grad;
                X_perturb = max(X_perturb, lb);
                X_perturb = min(X_perturb, ub);
                f1 = objectiveFunction(X_perturb);
                grad(d) = (f1 - f0) / h_grad;
            end
            X_grad = Pelicans(i, :) - alpha_grad * grad;
            X_grad = max(X_grad, lb);
            X_grad = min(X_grad, ub);
            Cost_grad = objectiveFunction(X_grad);
            if Cost_grad < Costs(i)
                Pelicans(i, :) = X_grad;
                Costs(i) = Cost_grad;
            end
            
            % ============ AŞAMA 2: KANAT ÇIRPMA ============
            % Yerel arama: konumun çevresinde rastgele küçük hareket
            % Arama yarıçapı iterasyonla küçülür: (1 - t/MaxIter)
            X_kanat = Pelicans(i, :) + R * (1 - t/MaxIter) * ...
                      (2*rand(1, nVar) - 1) .* Pelicans(i, :);
            
            % Sınırları uygula
            X_kanat = max(X_kanat, lb);
            X_kanat = min(X_kanat, ub);
            
            % Greedy seçim
            Cost_kanat = objectiveFunction(X_kanat);
            if Cost_kanat < Costs(i)
                Pelicans(i, :) = X_kanat;
                Costs(i) = Cost_kanat;
            end
        end
        
        % İterasyon sonu en iyiyi güncelle
        [iterBest, iterBestIdx] = min(Costs);
        if iterBest < BestCost
            BestCost = iterBest;
            BestPelican = Pelicans(iterBestIdx, :);
        end
        ConvergenceCurve(t) = BestCost;
    end
    
    %% 4.5) Bu çalıştırmanın sonucunu kaydet
    AllRunsBestCost(run)        = BestCost;
    AllRunsBestPelican(run, :)  = BestPelican;
    AllConvergenceCurves(run, :) = ConvergenceCurve';
    
    % Global en iyiyi güncelle
    if BestCost < GlobalBestCost
        GlobalBestCost = BestCost;
        GlobalBestPelican = BestPelican;
        GlobalBestRun = run;
    end
    
    fprintf('Run %2d → NPC: %.2f $ | NPV=%d, NWT=%d, NBat=%d\n', ...
        run, BestCost, round(BestPelican(1)), round(BestPelican(2)), round(BestPelican(3)));
end

%% 5) İSTATİSTİKSEL ANALİZ 
fprintf('\n==========================================\n');
fprintf('=== GPA SONUÇ ÖZETİ (%d Çalıştırma) ===\n', NumRuns);
fprintf('==========================================\n');
fprintf('En iyi NPC      : %.2f $\n', min(AllRunsBestCost));
fprintf('En kötü NPC     : %.2f $\n', max(AllRunsBestCost));
fprintf('Ortalama NPC    : %.2f $\n', mean(AllRunsBestCost));
fprintf('Standart sapma  : %.2f $\n', std(AllRunsBestCost));
fprintf('Medyan NPC      : %.2f $\n', median(AllRunsBestCost));

fprintf('\n--- GLOBAL EN İYİ ÇÖZÜM (Run %d) ---\n', GlobalBestRun);
fprintf('NPV  = %d\n', round(GlobalBestPelican(1)));
fprintf('NWT  = %d\n', round(GlobalBestPelican(2)));
fprintf('NBat = %d\n', round(GlobalBestPelican(3)));
fprintf('NPC  = %.2f $\n', GlobalBestCost);

%% 6) COE (Birim Enerji Maliyeti) HESAPLAMASI
% Parametreleri yükle
parametreler;

% Yıllık toplam yük (kWh)
total_load_annual = sum(PLoad) * 365;

% Sermaye geri kazanım faktörü - Eşitlik 15
CRF = (i_rate * (1 + i_rate)^n_lifetime) / ((1 + i_rate)^n_lifetime - 1);

% COE - Eşitlik 14
COE = (GlobalBestCost * CRF) / total_load_annual;

fprintf('COE  = %.4f $/kWh\n', COE);

%% 7) GRAFİKLER
% Grafikler ayrıca "sonuclar" klasörüne PNG olarak kaydedilir.
if ~exist('sonuclar', 'dir'), mkdir('sonuclar'); end

% Grafik 1: En iyi çalıştırmanın yakınsama eğrisi
f1 = figure;
plot(1:MaxIter, AllConvergenceCurves(GlobalBestRun, :), 'b-', 'LineWidth', 2);
xlabel('İterasyon');
ylabel('En İyi NPC ($)');
title(sprintf('GPA Yakınsama Eğrisi (En İyi Run: %d)', GlobalBestRun));
set(gca, 'YTickLabel', num2str(get(gca, 'YTick')', '%.0f'));
grid on;
f1.CurrentAxes.Toolbar.Visible = 'off';
exportgraphics(f1, fullfile('sonuclar', 'yakinsama_en_iyi.png'), 'Resolution', 150);

% Grafik 2: Tüm çalıştırmaların yakınsama eğrileri
f2 = figure;
hRuns = plot(1:MaxIter, AllConvergenceCurves', 'LineWidth', 1);
hold on;
hMean = plot(1:MaxIter, mean(AllConvergenceCurves), 'k-', 'LineWidth', 3);
xlabel('İterasyon');
ylabel('En İyi NPC ($)');
title('GPA Yakınsama Eğrileri (Tüm Çalıştırmalar + Ortalama)');
legend([hRuns(1), hMean], {'Çalıştırmalar', 'Ortalama'}, 'Location', 'northeast');
set(gca, 'YTickLabel', num2str(get(gca, 'YTick')', '%.0f'));
grid on;
f2.CurrentAxes.Toolbar.Visible = 'off';
exportgraphics(f2, fullfile('sonuclar', 'yakinsama_tum.png'), 'Resolution', 150);

% Grafik 3: Çalıştırma sonuçlarının dağılımı
f3 = figure;
bar(1:NumRuns, AllRunsBestCost);
hold on;
yline(mean(AllRunsBestCost), 'r--', 'LineWidth', 2, ...
      'Label', sprintf('Ortalama: %.2f', mean(AllRunsBestCost)));
xlabel('Çalıştırma No');
ylabel('En İyi NPC ($)');
title('Tüm Çalıştırmaların Sonuçları');
set(gca, 'YTickLabel', num2str(get(gca, 'YTick')', '%.0f'));
grid on;
f3.CurrentAxes.Toolbar.Visible = 'off';
exportgraphics(f3, fullfile('sonuclar', 'calistirma_dagilimi.png'), 'Resolution', 150);