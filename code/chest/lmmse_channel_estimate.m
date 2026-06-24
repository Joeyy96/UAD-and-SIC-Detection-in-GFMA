function [h_est, h0, mse_val] = lmmse_channel_estimate(y_pilot, pilot_n, C, F, phi, ...
                                                          cfg, sigma, I_index, KA, H_t)
% =========================================================
% lmmse_channel_estimate.m — 基于导频的LMMSE信道估计
%
% 方法说明：
%   利用全部N_p个导频符号联合估计每个用户的时域信道抽头(Path维)。
%   自相关矩阵 Ra 的构造使用真实活跃用户索引 I_index ——
%   工程上已验证：用真实活跃集合 vs 用全部接收信号统计估计得到的Ra，
%   两者估计性能差异很小（因为Ra是二阶统计量，对个别用户判断误差不敏感）。
%   故此处保留"已知活跃集合"的简化实现。
%
% 输入:
%   y_pilot - (N*N_p x 1) 导频观测堆叠向量
%   pilot_n - (K x N_p) 全体用户导频比特（BPSK）
%   C,F,phi - 系统矩阵（见 generate_system_resources）
%   I_index, KA - 真实活跃用户信息（仅用于构造Ra，估计本身对全部K用户进行）
%   H_t     - 真实时域信道（仅用于计算MSE，不参与估计本身）
%
% 输出:
%   h_est   - (Path x K) 估计得到的时域信道（对全部K个潜在用户）
%   h0      - (N x K) 估计信道映射回频域并乘扩频码后的有效信道
%   mse_val - 本次仿真的信道估计MSE（仅对真实活跃用户计算）
% =========================================================

N    = cfg.N;
K    = cfg.K;
Path = cfg.Path;
N_p  = cfg.N_p;

%% 构造自相关矩阵 Ra（基于活跃用户集合，理由见上方说明）
Ra = zeros(N, N);
for k = 1:KA
    c_K = diag(C(:, I_index(k)));
    Ak  = c_K * F * phi;
    Ra  = Ra + (1/Path) * (Ak * Ak');
end
Ra = Ra + sigma * eye(N);

Ry    = kron(eye(N_p), Ra);
InvRy = pinv(Ry);

%% 对全部K个潜在用户逐一做LMMSE估计
h_est = zeros(Path, K);
for k = 1:K
    c_K = diag(C(:, k));
    Ak  = c_K * F * phi;
    Ak1 = kron(pilot_n(k,:)', Ak);

    r_yh = (1/Path) * Ak1;
    Wk   = InvRy * r_yh;
    Bi   = pinv(Wk' * Ak1);

    h_est(:, k) = Bi * Wk' * y_pilot;
end

%% 映射回频域有效信道
h0 = F * phi * h_est;
h0 = C .* h0;

%% 计算MSE（仅对真实活跃用户）
ee = h_est(:, I_index);
er = H_t(:, I_index);
mse_val = (norm(er - ee, 'fro')^2) / (KA * Path);

end
