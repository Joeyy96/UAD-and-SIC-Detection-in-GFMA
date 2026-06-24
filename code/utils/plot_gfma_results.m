function plot_gfma_results(SNR_db, PFA1, PMD1, PFA2, PMD2, MSE, BER, SER, cfg)
% =========================================================
% plot_gfma_results.m — GFMA仿真结果可视化（3张图，对标参考论文风格）
%
% 图1: AUD检测性能 — PFA1/PMD1(Stage1阈值法) vs PFA2/PMD2(Stage2导频辅助法)
% 图2: 信道估计MSE
% 图3: MFRO-SIC的BER/SER性能
% =========================================================

if ~exist('output', 'dir')
    mkdir('output');
end
x=0:2:20;

%% ===== 图1: AUD检测性能 (PFA1/PMD1 vs PFA2/PMD2) =====
figure('Name','Fig1: AUD Performance','Position',[100 100 750 580]);

semilogy(x, PFA1, 'ro-', 'LineWidth',1.2, 'MarkerSize',7, ...
         'MarkerFaceColor','none', 'DisplayName','P_F, TB-UAD'); hold on;
semilogy(x, PFA2, 'rs-',  'LineWidth',1.2, 'MarkerSize',7, ...
         'MarkerFaceColor','none', 'DisplayName','P_F, PD-UAD');
semilogy(x, PMD1, 'bo-', 'LineWidth',1.2, 'MarkerSize',7, ...
         'MarkerFaceColor','none', 'DisplayName','P_M, TB-UAD');
semilogy(x, PMD2, 'bs-',  'LineWidth',1.2, 'MarkerSize',7, ...
         'MarkerFaceColor','none', 'DisplayName','P_M, PD-UAD');

grid on; box on;
set(gca, 'GridLineStyle', ':', 'FontSize', 11);
xlabel('SNR (dB)', 'FontSize',12);
ylabel('False Alarm and Miss Detect Rate', 'FontSize',12);
legend('Location','southwest', 'FontSize',10);
title(sprintf('活跃用户检测性能 (N=%d, K=%d, P_a=%.2f)', cfg.N, cfg.K, cfg.Pa), 'FontSize',12);
ylim_auto_pad(PFA1, PFA2, PMD1, PMD2);
saveas(gcf, fullfile('output','fig1_aud_performance.png'));

%% ===== 图2: 信道估计MSE =====
figure('Name','Fig2: Channel Estimation MSE','Position',[150 150 750 580]);

semilogy(x, MSE, 'k-s', 'LineWidth',1.2, 'MarkerSize',7, ...
         'MarkerFaceColor','none', 'DisplayName','LMMSE估计 (活跃用户)');

grid on; box on;
set(gca, 'GridLineStyle', ':', 'FontSize', 11);
xlabel('SNR (dB)', 'FontSize',12);
ylabel('Channel Estimation MSE', 'FontSize',12);
legend('Location','northeast', 'FontSize',10);
title('信道估计均方误差', 'FontSize',12);
saveas(gcf, fullfile('output','fig2_channel_mse.png'));

%% ===== 图3: MFRO-SIC (REMF/MMSE-SIC) 的BER/SER性能 =====
figure('Name','Fig3: MFRO-SIC BER-SER','Position',[200 200 750 580]);

semilogy(x, BER, 'r-s', 'LineWidth',1.2, 'MarkerSize',7, ...
         'MarkerFaceColor','none', 'DisplayName','BER, MFRO-SIC (REMF/MMSE-SIC)'); hold on;
semilogy(SNR_db, SER, 'b--s', 'LineWidth',1.2, 'MarkerSize',7, ...
         'MarkerFaceColor','none', 'DisplayName','SER, MFRO-SIC (REMF/MMSE-SIC)');

grid on; box on;
set(gca, 'GridLineStyle', ':', 'FontSize', 11);
xlabel('SNR per bit (dB)', 'FontSize',12);
ylabel('Bit Error Rate and Symbol Error Rate', 'FontSize',12);
legend('Location','southwest', 'FontSize',10);
title('MFRO-SIC数据检测性能（条件BER/SER）', 'FontSize',12);
saveas(gcf, fullfile('output','fig3_mfrosic_ber.png'));

fprintf('✓ 三张图已保存至 output/\n');
end


% ---------------------------------------------------------
% 子函数：根据数据范围自动设置y轴上下限，避免空白过多
% ---------------------------------------------------------
function ylim_auto_pad(varargin)
all_vals = [];
for i = 1:numel(varargin)
    v = varargin{i};
    v = v(v > 0 & isfinite(v));
    all_vals = [all_vals, v]; %#ok<AGROW>
end
if isempty(all_vals)
    return;
end
y_min = 10^floor(log10(min(all_vals)));
y_max = 10^ceil(log10(max(all_vals)));
ylim([max(y_min, 1e-6), min(y_max, 1)]);
end