function [C, H_t, H_f, H, F, phi] = generate_system_resources(cfg)
% =========================================================
% generate_system_resources.m — 生成扩频码、信道与系统映射矩阵
%
% 输出:
%   C    - (N x K) 用户扩频特征码矩阵，每列对应一个用户的签名码
%   H_t  - (Path x K) 时域信道（每用户Path条径的复增益）
%   H_f  - (N x K) 频域信道响应（经FFT映射矩阵变换）
%   H    - (N x K) 用户有效信道（扩频码 .* 频域信道）
%   F    - (N x N) DFT矩阵
%   phi  - (N x Path) 路径映射矩阵
% =========================================================

N    = cfg.N;
K    = cfg.K;
Path = cfg.Path;

% DFT矩阵：把时域Path个抽头映射到频域N个子载波
F = dftmtx(N);

% 路径映射矩阵：只取前Path个时延位置，其余补零
phi = [eye(Path); zeros(N-Path, Path)];

% 扩频特征码：(N x K)，元素为±1/sqrt(N)（归一化能量）
C = randsrc(N, K, [+1, -1]) / sqrt(N);

% 时域信道：每用户Path条独立复高斯径，归一化总功率
H_t = (randn(Path, K) + 1j*randn(Path, K)) / sqrt(2*Path);

% 频域信道：时域信道通过DFT+映射矩阵转换到频域
H_f = F * phi * H_t;

% 用户有效信道：扩频码逐元素乘频域信道
H = C .* H_f;

end
