function stats = compute_performance_stats(sk, esti_ind2, I_index, data_active_ref, ...
                                             pfa_stats, KA, K)
% =========================================================
% compute_performance_stats.m — 性能指标统计
%
% 指标说明（明确口径，避免与文献对比时产生歧义）：
%   PFA1/PMD1  - Stage1(阈值检测)的虚警率/漏检率
%   PFA2/PMD2  - Stage2(导频辅助检测，最终输出)的虚警率/漏检率
%   cond_BER   - 条件BER：仅统计"被正确检测为活跃"的用户的数据误码率
%                （即 success = |esti_ind2 ∩ I_index| 个用户）
%                漏检用户不计入此BER，因为其数据从未被检测流程处理；
%                漏检本身的代价已由PMD2单独表征。
%
% 输入:
%   sk              - MMSE-SIC检测出的符号 (KA3 x N_data)
%   esti_ind2       - AUD最终检测出的活跃用户索引
%   I_index         - 真实活跃用户索引
%   data_active_ref - (K x N_data) 真实发送数据符号（含非活跃用户的零行）
%   pfa_stats       - 来自 active_user_detection 的虚警/漏检统计结构体
%   KA, K           - 真实活跃用户数，潜在用户总数
%
% 输出: stats 结构体，字段见上方说明
% =========================================================

stats.PFA1 = pfa_stats.Nfa1 / (K - KA);
stats.PMD1 = pfa_stats.Nmd1 / KA;

if ~pfa_stats.valid
    % Stage1未检出任何用户，Stage2直接判定全员漏检
    stats.PFA2 = 0;
    stats.PMD2 = 1;
    stats.cond_BER = NaN;
    stats.cond_SER = NaN;
    stats.success  = 0;
    return;
end

stats.PFA2 = pfa_stats.Nfa2 / (K - KA);
stats.PMD2 = pfa_stats.Nmd2 / KA;

%% 条件BER/SER计算：仅对正确检测的活跃用户
common_ind = intersect(esti_ind2, I_index);
success = length(common_ind);
stats.success = success;

if success == 0
    stats.cond_BER = NaN;
    stats.cond_SER = NaN;
    return;
end

% 找到 common_ind 中每个用户在 esti_ind2 中的位置（用于索引sk）
sic_pos = zeros(success, 1);
for s = 1:success
    sic_pos(s) = find(esti_ind2 == common_ind(s));
end

sk_matched  = sk(sic_pos, :);
ref_matched = data_active_ref(common_ind, :);

N_data = size(sk, 2);

% SER: 符号错误率
ser_err = sum(sum(sk_matched ~= ref_matched));
stats.cond_SER = ser_err / (success * N_data);

% BER: 比特错误率（QPSK，每符号2比特，实部虚部各对应1比特符号判决）
real_err = sum(sum(real(sk_matched) ~= real(ref_matched)));
imag_err = sum(sum(imag(sk_matched) ~= imag(ref_matched)));
stats.cond_BER = (real_err + imag_err) / (2 * success * N_data);

end
