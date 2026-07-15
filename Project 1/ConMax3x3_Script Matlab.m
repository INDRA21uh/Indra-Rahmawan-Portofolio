%Program MATLAB untuk Pierce Skill SCore dan Metrik Evaluasi
%Indra Rahmawan_H061211012

% === Inisialisasi Contingency Table 3x3 ===
contingency_table = [
    50, 91, 71;    % y1 (Freezing Rain)
    47, 2364, 170; % y2 (Snow)
    54, 205, 3288  % y3 (Rain)
];

% contingency_table = [
%     82, 4, 0;  % Cat1
%     3, 114, 4; % Cat2
%     0, 1, 27  % Cat3
% ];

% contingency_table = [
%     7505, 159, 3;  % No Rain
%     22, 89, 5; % Moderated Rain
%     0, 4, 14  % Intense Rain
% ];

% === Hitung PSS ===
pss_value = calculate_pss(contingency_table);

% Definisikan label sebelum digunakan
labels = {'Freezing Rain', 'Snow', 'Rain'};

% === Metrik dari masing-masing fenomena ===
metrics = repmat(struct('TS', 0, 'theta', 0, 'B', 0, 'FAR', 0, 'H', 0, 'F', 0), 3, 1);

for i = 1:3
    TP = contingency_table(i,i); % true positive
    FP = sum(contingency_table(:,i)) - TP; % false positive
    FN = sum(contingency_table(i,:)) - TP; % false negative
    TN = sum(contingency_table(:)) - TP - FP - FN; % true negative
    table_2x2 = [TP, FN; FP, TN];
    metrics(i) = calculate_metrics(table_2x2);

    % Pindahkan debugging output ke dalam loop
    fprintf('\n=== Tabel 2x2 untuk y%d (%s) ===\n', i, labels{i});
    fprintf('            Observed o%d   Not o%d\n', i, i);
    fprintf('Predicted o%d     %4d        %6d\n', i, TP, FN);
    fprintf('Not o%d           %4d        %6d\n', i, FP, TN);
end


% === Plot ===
figure('Color','w');
axis off;
hold on;

% Set font to monospaced for alignment
fontname = 'Courier';
fontsize = 10;

% Header
text(0.2, 1.05, 'Confusion Matrix 3x3 (Freezing Rain, Snow, Rain) Wilks D. S. (2019)', ...
    'FontWeight','bold','FontSize',11);

% === Full 3x3 Contingency Table ===
text(0.0, 0.95, 'Full 3x3 Contingency Table', 'FontWeight','bold', 'FontName',fontname, 'FontSize',fontsize);
text(0.00, 0.90, '        o1     o2     o3', 'FontName',fontname, 'FontSize',fontsize);
for i = 1:3
    row = sprintf('y%d    %5d  %5d  %5d', i, contingency_table(i,1), contingency_table(i,2), contingency_table(i,3));
    text(0.00, 0.90 - 0.04*i, row, 'FontName',fontname, 'FontSize',fontsize);
end

% Tambahkan nilai PSS
text(0.00, 0.90 - 0.04*4, sprintf('PSS = %.4f', pss_value), ...
    'FontWeight','bold', 'FontName',fontname, 'FontSize',fontsize);

% === Tabel & Metrik untuk masing-masing fenomena ===
x_start = 0.265;
x_gap = 0.22;
y_top = 0.95;
dy = 0.035;

labels = {'Freezing Rain', 'Snow', 'Rain'};
x_pos = [0.5, 0.7, 0.9];  % Posisi untuk tabel setiap fenomena

for i = 1:3
    x = x_start + (i-1)*x_gap;
    m = metrics(i);
    
    % Judul untuk setiap fenomena
    text(x, y_top, labels{i}, 'FontWeight','bold', 'FontName',fontname, 'FontSize',fontsize);
    
    % Hitung langsung dari contingency_table
    TP = contingency_table(i,i);
    FP = sum(contingency_table(:,i)) - TP;
    FN = sum(contingency_table(i,:)) - TP;
    TN = sum(contingency_table(:)) - TP - FP - FN;
    
    % Tabel 2x2 (otomatis dari data)
    text(x, y_top - dy, sprintf('         o%d     not o%d', i, i), 'FontName',fontname, 'FontSize',fontsize);
    text(x, y_top - 2*dy, sprintf('y%d     %4d   %6d', i, TP, FN), 'FontName',fontname, 'FontSize',fontsize);
    text(x, y_top - 3*dy, sprintf('not y%d %4d   %6d', i, FP, TN), 'FontName',fontname, 'FontSize',fontsize);
    
    % Metrik
    x_shift = 0.04;  % Geser ke kanan sebesar 0.04

    text(x + x_shift, y_top - 4.8*dy, sprintf('TS  = %.3f', m.TS), 'FontName',fontname, 'FontSize',fontsize);
    text(x + x_shift, y_top - 5.8*dy, sprintf('θ   = %.1f', m.theta), 'FontName',fontname, 'FontSize',fontsize);
    text(x + x_shift, y_top - 6.8*dy, sprintf('B   = %.2f', m.B), 'FontName',fontname, 'FontSize',fontsize);
    text(x + x_shift, y_top - 7.8*dy, sprintf('FAR = %.3f', m.FAR), 'FontName',fontname, 'FontSize',fontsize);
    text(x + x_shift, y_top - 8.8*dy, sprintf('H   = %.3f', m.H), 'FontName',fontname, 'FontSize',fontsize);
    text(x + x_shift, y_top - 9.8*dy, sprintf('F   = %.3f', m.F), 'FontName',fontname, 'FontSize',fontsize);
    %text(x + x_shift, y_top - 10.8*dy, sprintf('PSS   = %.3f', m.PSS), 'FontName',fontname, 'FontSize',fontsize);
end

% Fungsi Hitung PSS
function pss = calculate_pss(contingency_table)
    total_observations = sum(contingency_table(:));
    p = contingency_table / total_observations;
    observed_prob = sum(p, 2);
    predicted_prob = sum(p, 1);
    hits = sum(diag(p));
    random_hits = sum(observed_prob .* predicted_prob');
    normalization = 1 - sum(predicted_prob.^2);
    pss = (hits - random_hits) / normalization;
end

% Fungsi Hitung Metrik
function metrics = calculate_metrics(table)
    TP = table(1,1); % hits
    FP = table(1,2); % false alarms
    FN = table(2,1); % misses
    TN = table(2,2); % correct negatives

    metrics.TS = TP / (TP + FN + FP);
    metrics.theta = (TP * TN) / (FP * FN);  % hati-hati kalau FP/FN = 0
    metrics.B = (TP + FP) / (TP + FN);      % Bias score
    metrics.FAR = FP / (TP + FP);           % False Alarm Rate
    metrics.H = TP / (TP + FN);             % Hit Rate
    metrics.F = FP / (FP + TN);             % False Alarm Ratio
    metrics.PSS = (TP / (TP + FN))- (FP / (FP + TN));
end
