function sk = mfro_sic_detect(yd, h0, esti_ind2, cfg, sigma)
% =========================================================
% mfro_sic_detect.m — MFRO-SIC (Multiple-Feedback Reliability-Ordered SIC)
%                       多用户数据检测
%
% 本函数结构直接对应原始已验证代码（逐符号、逐用户循环），仅做了
% 模块化封装，未改变任何计算逻辑或运算顺序。
%
% 核心改进（相对传统贪心式MMSE-SIC）：
%   (1) 可靠性排序 (Reliability Ordering)：
%       每步检测前，对所有未检测用户计算
%           L0_i = h_i' * pinv(Ra) * h_i
%           L_i  = 1/(1-L0_i) * |Re(z_i) + Im(z_i)|
%       并选L最大的用户优先检测。
%   (2) 多候选反馈 (Multiple Feedback)：
%       对软判决落入不确定区(|Re|,|Im|<=dth)的符号，枚举S个候选星座点，
%       每个候选触发对剩余未检测用户的完整重新检测，最终基于
%       ||yd(:,m) - H_0*候选完整符号向量||^2 的全局残差选择最优候选。
% =========================================================

N         = cfg.N;
mod_order = cfg.mod_order;
S         = cfg.S;
dth       = cfg.dth;

KA3    = length(esti_ind2);
N_data = size(yd, 2);

H_0 = h0(:, esti_ind2);
sk  = zeros(KA3, N_data);

for m = 1:N_data
    y      = yd(:, m);
    sre    = zeros(KA3, 1);
    H2     = H_0;
    order0 = 1:KA3;
    Ra2    = H2 * H2' + sigma * eye(N);

    for s = 1:KA3
        n_remain = KA3 - s + 1;

        z  = (pinv(Ra2) * H2)' * y;
        L0 = zeros(1, n_remain);
        L  = zeros(1, n_remain);
        for s1 = 1:n_remain
            L0(s1) = H2(:,s1)' * pinv(Ra2) * H2(:,s1);
            L(s1)  = (1/(1 - L0(s1))) * abs(real(z(s1)) + imag(z(s1)));
        end
        ord_pos = find(L == max(L), 1);
        ind     = order0(ord_pos);

        if abs(real(z(ord_pos))) > dth && abs(imag(z(ord_pos))) > dth
            sre(ind) = quantize_symbol(z(ord_pos), mod_order);
        else
            %% --- 多候选反馈：枚举S个候选，触发剩余用户完整重新检测 ---
            constellation = [ sqrt(2)/2+1j*sqrt(2)/2, -sqrt(2)/2+1j*sqrt(2)/2, ...
                               sqrt(2)/2-1j*sqrt(2)/2, -sqrt(2)/2-1j*sqrt(2)/2 ];
            distance = abs(z(ord_pos) - constellation);
            [~, indS] = sort(distance);
            candidates = constellation(indS(1:S));

            H2_tilde = H2;
            H2_tilde(:, ord_pos) = [];
            order0_tilde = order0;
            order0_tilde(ord_pos) = [];

            cost = zeros(1, S);
            smf  = zeros(KA3, S);

            for j = 1:S
                skmf = zeros(KA3, 1);
                skmf(ind) = candidates(j);

                yrmf = y - H2(:, ord_pos) * skmf(ind);
                Ramf = Ra2 - H2(:, ord_pos) * H2(:, ord_pos)';

                for l = 1:(n_remain-1)
                    zmf = (pinv(Ramf) * H2_tilde(:,l))' * yrmf;
                    skmf(order0_tilde(l)) = quantize_symbol(zmf, mod_order);
                    yrmf = yrmf - H2_tilde(:,l) * skmf(order0_tilde(l));
                    Ramf = Ramf - H2_tilde(:,l) * H2_tilde(:,l)';
                end

                smf(:,j) = sre + skmf;
                cost(j)  = norm(yd(:,m) - H_0 * smf(:,j))^2;
            end

            [~, jopt] = min(cost);
            sre(ind) = candidates(jopt);
        end

        y   = y - H2(:, ord_pos) * sre(ind);
        Ra2 = Ra2 - H2(:, ord_pos) * H2(:, ord_pos)';
        H2(:, ord_pos)  = [];
        order0(ord_pos) = [];
    end

    sk(:, m) = sre;
end

end