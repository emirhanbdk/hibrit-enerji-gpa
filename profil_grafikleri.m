%% GİRDİ PROFİLİ GRAFİKLERİ
% Saatlik yük, rüzgar hızı, güneş ışınımı ve ortam sıcaklığı profillerini çizer
% ve "sonuclar" klasörüne PNG olarak kaydeder.

clear
clc

% Parametreleri yükle (PLoad, V, G_t, Tamb)
parametreler;

saat = 1:24;
if ~exist('sonuclar', 'dir'), mkdir('sonuclar'); end

%% Saatlik yük talebi
f1 = figure('Name', 'Yuk Profili', 'Color', 'w');
plot(saat, PLoad, '-o', 'LineWidth', 2, 'MarkerFaceColor', 'b', 'MarkerSize', 6);
xlabel('Saat (h)', 'FontSize', 12);
ylabel('Yük Talebi P_{LD} (kW)', 'FontSize', 12);
title('Saatlik Yük Talebi Profili', 'FontSize', 13);
grid on;
xlim([1 24]);
xticks(1:2:24);
set(gca, 'FontSize', 11);
f1.CurrentAxes.Toolbar.Visible = 'off';
exportgraphics(f1, fullfile('sonuclar', 'profil_yuk.png'), 'Resolution', 150);

%% Saatlik rüzgar hızı
f2 = figure('Name', 'Ruzgar Hizi', 'Color', 'w');
plot(saat, V, '-s', 'LineWidth', 2, 'Color', [0.2 0.6 0.2], ...
     'MarkerFaceColor', [0.2 0.6 0.2], 'MarkerSize', 6);
xlabel('Saat (h)', 'FontSize', 12);
ylabel('Rüzgar Hızı V (m/s)', 'FontSize', 12);
title('Saatlik Rüzgar Hızı Profili', 'FontSize', 13);
grid on;
xlim([1 24]);
xticks(1:2:24);
set(gca, 'FontSize', 11);
f2.CurrentAxes.Toolbar.Visible = 'off';
exportgraphics(f2, fullfile('sonuclar', 'profil_ruzgar.png'), 'Resolution', 150);

%% Saatlik güneş ışınımı ve ortam sıcaklığı (çift eksen)
f3 = figure('Name', 'Isinim ve Sicaklik', 'Color', 'w');

yyaxis left
plot(saat, G_t, '-o', 'LineWidth', 2, 'MarkerFaceColor', [1 0.6 0], ...
     'Color', [1 0.6 0], 'MarkerSize', 6);
ylabel('Güneş Işınımı G_{SR} (W/m^2)', 'FontSize', 12);
ylim([0 900]);

yyaxis right
plot(saat, Tamb, '-s', 'LineWidth', 2, 'MarkerFaceColor', [0.7 0 0], ...
     'Color', [0.7 0 0], 'MarkerSize', 6);
ylabel('Ortam Sıcaklığı T_{amb} (°C)', 'FontSize', 12);
ylim([22 32]);

xlabel('Saat (h)', 'FontSize', 12);
title('Saatlik Güneş Işınımı ve Ortam Sıcaklığı', 'FontSize', 13);
grid on;
xlim([1 24]);
xticks(1:2:24);
legend('G_{SR} (W/m^2)', 'T_{amb} (°C)', 'Location', 'best', 'FontSize', 10);
set(gca, 'FontSize', 11);
f3.CurrentAxes.Toolbar.Visible = 'off';
exportgraphics(f3, fullfile('sonuclar', 'profil_isinim_sicaklik.png'), 'Resolution', 150);
