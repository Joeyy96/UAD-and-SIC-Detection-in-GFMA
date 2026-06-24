function cfg = gfma_config()
% =========================================================
% gfma_config.m — MC-CDMA免授权大规模接入系统参数配置
%
% 系统模型：上行、单天线、过载（K >> N），免授权随机接入
% 波形：基于OFDM原理的MC-CDMA（扩频码+子载波映射）
% =========================================================

%% ---- 系统规模参数 ----
cfg.N       = 16;      % 子载波数（扩频码长度）
cfg.K       = 100;      % 潜在用户数（过载：K > N）
cfg.Pa      = 0.05;     % 用户活跃概率（活跃用户数服从二项分布）
cfg.Path    = 2;        % 信道路径数（每用户多径数）

%% ---- 帧结构参数 ----
cfg.N_f     = 256;      % 帧长度（每帧总符号数）
cfg.N_p     = 64;       % 每帧导频符号数
cfg.G       = cfg.N_f / cfg.N_p;  % 导频间隔（每G个符号中1个导频）

%% ---- 调制参数 ----
cfg.pilot_mod    = 'BPSK';   % 导频调制：BPSK
cfg.data_mod     = 'QPSK';   % 数据调制：QPSK（4-QAM, UnitAveragePower）
cfg.mod_order    = 4;        % 数据调制阶数
cfg.bit_per_sym  = 2;        % 每数据符号比特数（QPSK）

%% ---- 检测/估计参数 ----
cfg.Nc      = 4;        % 导频检测容错门限（误码数 <= Nc 判定为活跃）
cfg.S       = 4;         % SIC候选符号搜索数（星座点候选个数）
cfg.dth     = 0.1;       % 软判决置信门限（用于触发候选搜索）

%% ---- 仿真控制参数 ----
cfg.iterations = 100;  % 蒙特卡洛迭代次数

fprintf('GFMA配置: N=%d 子载波, K=%d 潜在用户, Pa=%.2f, Path=%d径\n', ...
        cfg.N, cfg.K, cfg.Pa, cfg.Path);
fprintf('帧结构: N_f=%d, N_p=%d 导频, G=%d (导频间隔)\n', ...
        cfg.N_f, cfg.N_p, cfg.G);
end
