function [y_pilot_n, yd, y_pilot] = apply_gfma_channel(frame, H, cfg, sigma)
% =========================================================
% apply_gfma_channel.m — 信道传播 + 噪声 + 导频/数据观测分离
%
% 输入:
%   frame - (K x N_f) 发射帧
%   H     - (N x K) 用户有效信道
%   sigma - 噪声方差
%
% 输出:
%   y_pilot_n - (N x N_p) 仅导频位置的接收信号
%   yd        - (N x (N_f-N_p)) 仅数据位置的接收信号（导频列已剔除）
%   y_pilot   - (N*N_p x 1) y_pilot_n按列堆叠的向量形式（供LMMSE估计用）
% =========================================================

N   = cfg.N;
N_f = cfg.N_f;
N_p = cfg.N_p;
G   = cfg.G;

% 噪声：复高斯，方差为sigma
n = sqrt(sigma) * (randn(N, N_f) + 1j*randn(N, N_f)) / sqrt(2);

% 接收信号：(N x N_f) = H * frame + noise
yr = H * frame + n;
yd = yr;

% 提取导频位置的观测，并在yd中清零（剔除导频列，只留数据列）
y_pilot_n = zeros(N, N_p);
for i = 1:N_p
    y_pilot_n(:, i) = yr(:, G*(i-1)+1);
    yd(:, G*(i-1)+1) = 0;
end
yd(:, all(yd==0, 1)) = [];   % 移除已清零的导频列，只保留数据列

y_pilot = reshape(y_pilot_n, N*N_p, 1);

end
