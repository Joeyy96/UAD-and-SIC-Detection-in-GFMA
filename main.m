% =========================================================
% 基于压缩感知的免授权大规模接入系统仿真平台
% Grant-Free Massive Access (GFMA) Simulation Platform
% AUD (Active User Detection) + LMMSE Channel Estimation + MMSE-SIC
%
% 系统模型: 上行, 单天线, MC-CDMA (基于OFDM), 过载 (K >> N)
% =========================================================

clear; clc; close all;
addpath(genpath('code'));

%% ===== 系统配置 =====
cfg = gfma_config();

%% ===== SNR扫描范围 =====
ebn0_db = 0:2:20;
SNR_db  = ebn0_db + 10*log10(cfg.bit_per_sym);

n_snr = length(SNR_db);

%% ===== 结果容器 =====
PFA1 = zeros(1, n_snr);  PMD1 = zeros(1, n_snr);
PFA2 = zeros(1, n_snr);  PMD2 = zeros(1, n_snr);
MSE  = zeros(1, n_snr);
BER  = zeros(1, n_snr);
SER  = zeros(1, n_snr);

fprintf('========================================\n');
fprintf('  GFMA 仿真启动: N=%d, K=%d, Pa=%.2f\n', cfg.N, cfg.K, cfg.Pa);
fprintf('========================================\n\n');

%% ===== 主仿真循环 =====
for si = 1:n_snr
    snr_db = SNR_db(si);
    sigma  = 10^(-snr_db/10);

    acc_PFA1=0; acc_PMD1=0; acc_PFA2=0; acc_PMD2=0;
    acc_MSE=0;  acc_BER=0;  acc_SER=0;
    valid_iter = 0;   % 用于BER/SER平均的有效迭代数（success>0）

    for it = 1:cfg.iterations
        %% --- 系统资源生成 ---
        [C, H_t, H_f, H, F, phi] = generate_system_resources(cfg);
        [KA, I_index] = generate_active_users(cfg);

        %% --- 帧生成（BPSK导频 + QPSK数据交织） ---
        [frame, pilot_bits, data_syms, pilot_n, ~] = generate_frame(cfg, KA, I_index);

        %% --- 信道传播 ---
        [y_pilot_n, yd, y_pilot] = apply_gfma_channel(frame, H, cfg, sigma);

        %% --- LMMSE信道估计 ---
        [h_est, h0, mse_val] = lmmse_channel_estimate(y_pilot, pilot_n, C, F, phi, ...
                                                         cfg, sigma, I_index, KA, H_t);
        acc_MSE = acc_MSE + mse_val;

        %% --- 活跃用户检测（两级） ---
        [esti_ind, esti_ind2, pfa_stats] = active_user_detection(h_est, h0, y_pilot_n, ...
                                                                    pilot_n, cfg, sigma, ...
                                                                    I_index, KA);
        acc_PFA1 = acc_PFA1 + pfa_stats.Nfa1/(cfg.K-KA);
        acc_PMD1 = acc_PMD1 + pfa_stats.Nmd1/KA;

        if isempty(esti_ind2)
            acc_PFA2 = acc_PFA2 + 0;
            acc_PMD2 = acc_PMD2 + 1;
            continue;   % 无法进行后续数据检测
        end
        acc_PFA2 = acc_PFA2 + pfa_stats.Nfa2/(cfg.K-KA);
        acc_PMD2 = acc_PMD2 + pfa_stats.Nmd2/KA;

        %% --- MMSE-SIC 数据检测 ---
        sk = mfro_sic_detect(yd, h0, esti_ind2, cfg, sigma);

        %% --- 性能统计 ---
        stats = compute_performance_stats(sk, esti_ind2, I_index, data_syms, ...
                                            pfa_stats, KA, cfg.K);

        if stats.success > 0
            acc_BER = acc_BER + stats.cond_BER;
            acc_SER = acc_SER + stats.cond_SER;
            valid_iter = valid_iter + 1;
        end
    end

    PFA1(si) = acc_PFA1 / cfg.iterations;
    PMD1(si) = acc_PMD1 / cfg.iterations;
    PFA2(si) = acc_PFA2 / cfg.iterations;
    PMD2(si) = acc_PMD2 / cfg.iterations;
    MSE(si)  = acc_MSE  / cfg.iterations;
    if valid_iter > 0
        BER(si) = acc_BER / valid_iter;
        SER(si) = acc_SER / valid_iter;
    else
        BER(si) = NaN;
        SER(si) = NaN;
    end

    fprintf('SNR=%5.1fdB | PFA1=%.4f PMD1=%.4f | PFA2=%.4f PMD2=%.4f | MSE=%.4e | BER=%.4e\n', ...
            snr_db, PFA1(si), PMD1(si), PFA2(si), PMD2(si), MSE(si), BER(si));
end

%% ===== 绘图与保存 =====
plot_gfma_results(SNR_db, PFA1, PMD1, PFA2, PMD2, MSE, BER, SER, cfg);

save('output/gfma_sim_result.mat', 'SNR_db','PFA1','PMD1','PFA2','PMD2','MSE','BER','SER','cfg');
fprintf('\n仿真完成，结果已保存至 output/\n');
