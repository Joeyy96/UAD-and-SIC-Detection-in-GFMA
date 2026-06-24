# 基于REMF/MMSE-SIC的免授权大规模接入系统仿真平台

> Grant-Free Massive Access (GFMA) over MC-CDMA: Joint Active User Detection, MMSE Channel Estimation, and REMF/MMSE-SIC Multi-User Detection

[![MATLAB](https://img.shields.io/badge/MATLAB-R2021b+-orange.svg)]()

本项目实现了一套上行**免授权大规模接入（Grant-Free Massive Access）**仿真平台。系统采用基于OFDM原理的MC-CDMA波形、单天线接收，工作在**过载场景**（潜在用户数 K=100 远大于子载波数 N=16）。

---

## 核心结果一览

**信道估计性能**：MMSE信道估计在不同系统规模（K）与导频长度（N_p）下均表现出活跃用户信道估计MSE显著低于非活跃用户（数量级差异），验证了估计方法对活跃/非活跃用户的区分能力随SNR提升而增强。

- [信道估计MSE vs SNR，不同潜在用户数K](results/fig1_mse_vs_k.pdf)
- [信道估计MSE vs SNR，不同导频长度Np](results/fig2_mse_vs_np.pdf)

**TB-UAD阈值选择（ROC分析）**：通过ROC曲线（成功检测率 vs 虚警率）确定TB-UAD的判决门限λ，曲线上标出了λ=1σ²、2σ²、3σ²三个典型阈值对应的工作点，为后续FAMD性能分析提供阈值选择依据。

- [TB-UAD ROC曲线（不同SNR与阈值λ）](results/fig3_tbuad_roc.pdf)

**TB-UAD的虚警率/漏检率（FAMD）**：在确定阈值后，进一步对比TB-UAD单独工作与引入导频辅助检测（不同容错门限N_c）后的虚警率（P_F）与漏检率（P_M）随SNR的变化，体现了第二级导频辅助检测对第一级粗筛结果的修正效果。

- [TB-UAD及导频辅助检测的FAMD性能](results/fig4_tbuad_famd.pdf)

**双阶段完整UAD的FAMD vs 激活概率**：将完整的两级UAD方案放到不同用户激活概率（0.02~0.16）下测试，**关键发现**——虚警率（P_F）始终保持在10⁻⁴量级且增长平缓，漏检率（P_M）随激活概率上升但未出现陡峭的性能崩溃，体现了本方案不依赖压缩感知稀疏性假设（RIP条件）的鲁棒性。

- [双阶段UAD的FAMD vs 激活概率](results/fig5_uad_famd_vs_pa.pdf)

**REMF/MMSE-SIC数据检测性能**：对比传统MMSE-SIC，以及本文REMF/MMSE-SIC（不同置信门限d_th=0.1和0.3）的BER/SER表现，REMF/MMSE-SIC在中高SNR区间相比传统MMSE-SIC有明显性能提升，验证了可靠性排序与多候选反馈机制的有效性。

- [REMF/MMSE-SIC vs 传统MMSE-SIC的BER/SER](results/fig6_remfmmsesic_ber.pdf)

完整的算法设计、复杂度分析与误差传播分析见 **[theory/theory.md](theory/theory.md)**。

---

## 系统架构

\`\`\`
潜在用户池 (K=100, 过载场景远大于子载波数N=16)
        │
        ├─ 用户活跃性: KA ~ Binomial(K, Pa)   ← mMTC业务稀疏性建模
        │
帧结构 (N_f=128, BPSK导频+QPSK数据交织排列)
        │
扩频映射: 每用户唯一签名码 C(:,k) ∈ {±1}^N/√N
        │
信道: 上行多径 H_t(Path=2径) → 频域H_f=F·φ·H_t → 有效信道 H=C.*H_f
        │
   接收信号 y = H·frame + noise (单天线)
        │
   ┌────┴────┐
   │ 导频部分 │──→ [1] LMMSE信道估计 ──→ [2] 两级活跃用户检测(AUD)
   └────┬────┘         │                    Stage1: 阈值法
        │               │                    Stage2: 导频辅助纠错法
   ┌────┴────┐         │
   │ 数据部分 │──→ [3] REMF/MMSE-SIC多用户检测 ──→ 条件BER/SER统计
   └─────────┘    (可靠性排序+多候选反馈)
\`\`\`

## 核心创新点

| # | 创新点 | 一句话说明 |
|---|--------|-----------|
| 1 | 两级AUD设计 | 阈值粗筛+导频精筛，相比已发表MMSE-based UAD算法降低检测复杂度，Nc可调节PFA/PMD平衡 |
| 2 | 非稀疏鲁棒性 | 不依赖压缩感知的RIP稀疏性假设，准非稀疏区间(Pa=0.16)仍保持低虚警率 |
| 3 | 工程路线对齐 | LMMSE信道估计路线与3GPP标准DMRS方案一致，优于压缩感知的硬件适配性 |
| 4 | REMF/MMSE-SIC检测 | 可靠性排序抑制误差传播 + 多候选反馈(List Decoding思想)提升边界判决可靠性 |

详细推导、复杂度分析（O(·)表达式）与误差传播机制分析，见 **[theory/theory.md](theory/theory.md)**。

## 性能指标说明

| 指标 | 定义 |
|------|------|
| PFA1/PMD1 | Stage1(阈值检测TB-UAD)的虚警率/漏检率 |
| PFA2/PMD2 | Stage2(导频辅助检测PD-UAD，最终输出)的虚警率/漏检率 |
| MSE | LMMSE信道估计均方误差(仅对真实活跃用户) |
| 条件BER/SER | 仅统计被正确检测为活跃的用户的数据检测误码率；漏检代价已由PMD2单独表征 |

## 快速开始

\`\`\`matlab
cd CS_GFMA_Project
main
\`\`\`

## 文件结构

\`\`\`
CS_GFMA_Project/
├── README.md
├── main.m
├── code/
│   ├── system/      % 系统资源生成(扩频码/信道/活跃用户/帧)
│   ├── channel/      % 信道传播
│   ├── chest/         % LMMSE信道估计
│   ├── aud/            % 两级活跃用户检测
│   ├── detection/      % REMF/MMSE-SIC多用户数据检测
│   └── utils/            % 性能统计与可视化
├── theory/
│   ├── theory.md                   % 算法设计+复杂度分析+误差传播分析
└── results/                        % 仿真结果图
\`\`\`

## 已知简化与设计取舍

1. 信道估计的Ra矩阵使用真实活跃用户集合构造；工程验证表明该简化与盲估计的性能差异很小（二阶统计量对个别用户判断误差不敏感）
2. 应用于QPSK，候选搜索深度固定为S=4，仅对落入不确定区(|Re|,|Im|≤dth)的符号触发
3. 当前为算法级MATLAB仿真验证，未涉及硬件定点化或FPGA/ASIC层面实测

## 参考文献

1. Jiatian Zhang, Peng Pan, Lie-Liang Yang, and Robert G. Maunder. "Channel estimation and user activity identification in massive grant-free multiple-access." IEEE Open Journal of Vehicular Technology, 1:296–316, 2020.
2. Thomas Hesketh, Peng Li, Rodrigo C. de Lamare, and Stephen Wales. "Multi-feedback successive interference cancellation with dynamic log-likelihood-ratio based reliability ordering." In ISWCS 2013; The Tenth International Symposium on Wireless Communication Systems, pages 1–5, 2013.