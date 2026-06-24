function [frame, pilot_bits, data_syms, pilot_n, y_pilot_n] = generate_frame(cfg, KA, I_index)
% =========================================================
% generate_frame.m — 生成混合帧结构：BPSK导频 + QPSK数据交织排列
%
% 帧结构（每 G 个符号为一组，组内第1个为导频，其余为数据）:
%   [pilot_1, data_1_1, ..., data_1_(G-1), pilot_2, data_2_1, ...]
%
% 仅活跃用户（I_index）填入真实导频/数据，非活跃用户对应行为全零
%
% 输出:
%   frame      - (K x N_f) 完整发射帧（含导频+数据，非活跃用户置零）
%   pilot_bits - (K x N_p) 导频比特矩阵（BPSK, ±1），所有用户都生成
%                （供信道估计端比对使用，未激活用户行在frame中已置零）
%   data_syms  - (K x N_f-N_p) 全体用户的QPSK数据符号（未激活用户行
%                在frame中置零，但此处保留原始符号供BER参考计算）
%   pilot_n    - (K x N_p) 同 pilot_bits，命名兼容旧代码
%   y_pilot_n  - 占位返回（在 apply_gfma_channel 中生成，此处不使用）
% =========================================================

K      = cfg.K;
N_f    = cfg.N_f;
N_p    = cfg.N_p;
G      = cfg.G;
M      = cfg.mod_order;

%% 1. 生成导频比特（BPSK，全体用户）
pilot_bits = randsrc(K, N_p, [+1, -1]);
pilot_n    = pilot_bits;

% 仅保留活跃用户的导频，非活跃用户置零
pilots_active = zeros(K, N_p);
for i = 1:KA
    pilots_active(I_index(i), :) = pilot_bits(I_index(i), :);
end

%% 2. 生成数据符号（QPSK，全体用户）
b = randsrc(K, N_f - N_p, [0:1:M-1]);
data_syms = qammod(b, M, 'UnitAveragePower', true);

% 仅保留活跃用户的数据，非活跃用户置零
data_active = zeros(K, N_f - N_p);
for i = 1:KA
    data_active(I_index(i), :) = data_syms(I_index(i), :);
end

%% 3. 按帧结构交织排列：每G个符号中，第1个为导频，其余为数据
frame = zeros(K, N_f);
for i = 1:N_p
    frame(:, (i*G-(G-1):i*G)) = [pilots_active(:,i), ...
                                  data_active(:, ((G-1)*(i-1)+1):((G-1)*i))];
end

y_pilot_n = [];   % 占位，由信道传播后在接收端生成

end
