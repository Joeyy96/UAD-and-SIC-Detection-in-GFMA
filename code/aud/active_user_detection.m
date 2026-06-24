function [esti_ind, esti_ind2, pfa_stats] = active_user_detection(h_est, h0, y_pilot_n, ...
                                                                     pilot_n, cfg, sigma, ...
                                                                     I_index, KA)
% =========================================================
% active_user_detection.m — 两级活跃用户检测（AUD）
%
% Stage 1: 阈值检测 — 基于信道增益 ||h_est_k||^2 与噪声方差阈值比较
% Stage 2: 导频辅助检测 — 对Stage1判定的候选集合，用MMSE滤波器解出
%          导频比特，与已知导频比对纠错数，纠错数<=Nc才最终判定为活跃
%
% 输出:
%   esti_ind   - Stage1检测出的活跃用户索引
%   esti_ind2  - Stage2（最终）检测出的活跃用户索引
%   pfa_stats  - 结构体，包含两阶段的虚警数(Nfa)和漏检数(Nmd)
% =========================================================

N   = cfg.N;
K   = cfg.K;
Nc  = cfg.Nc;

%% ---- Stage 1: 阈值检测 ----
threshold = sigma;
gain = zeros(1, K);
for k = 1:K
    gain(k) = norm(h_est(:,k), 2)^2;
end
esti_ind = find(gain > threshold);

% Stage1 虚警/漏检统计
Nfa1 = sum(~ismember(esti_ind, I_index));
Nmd1 = sum(~ismember(I_index, esti_ind));

%% ---- Stage 2: 导频辅助检测 ----
KA2 = length(esti_ind);
if KA2 == 0
    esti_ind2 = [];
    pfa_stats = struct('Nfa1', Nfa1, 'Nmd1', Nmd1, 'Nfa2', 0, 'Nmd2', KA, 'valid', false);
    return;
end

N_p = cfg.N_p;
H_02 = h0(:, esti_ind);

H_real = h0(:, I_index);
Ry2 = H_real * H_real' + sigma * eye(N);
W_mmseuad = pinv(Ry2) * H_02;

p_esti = zeros(KA2, N_p);
for p_idx = 1:N_p
    yp = y_pilot_n(:, p_idx);
    zp = W_mmseuad' * yp;
    p_esti(:, p_idx) = sign(real(zp));
end

Nperror = zeros(1, KA2);
for p1 = 1:KA2
    Nperror(p1) = sum(p_esti(p1,:) ~= pilot_n(esti_ind(p1), :));
end

uai_ind   = find(Nperror <= Nc);
esti_ind2 = esti_ind(uai_ind);

% Stage2 虚警/漏检统计
Nfa2 = sum(~ismember(esti_ind2, I_index));
Nmd2 = sum(~ismember(I_index, esti_ind2));

pfa_stats = struct('Nfa1', Nfa1, 'Nmd1', Nmd1, 'Nfa2', Nfa2, 'Nmd2', Nmd2, 'valid', true);

end
