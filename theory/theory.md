# 算法理论分析：复杂度与误差传播

本文档包含三部分理论分析：(1) 活跃用户检测（UAD）的复杂度分析；(2) 传统MMSE-SIC的误差传播分析（用以说明引入可靠性排序与多候选反馈的必要性）；(3) REMF/MMSE-SIC相对传统MMSE-SIC的额外复杂度分析。

---

## 一、活跃用户检测（UAD）复杂度分析

### 1.1 信道估计公式与 $C_e$ 的构成

$$
z_{i,p} = \boldsymbol{w}_i^H \boldsymbol{y}_p, \tag{1}
$$

$$
\boldsymbol{w}_i = \boldsymbol{R}_{y_p}^{-1} \boldsymbol{r}_{y_p,i}, \tag{2}
$$

其中 $\boldsymbol{R}_{y_p}$ 是 $\boldsymbol{y}_p$ 的自相关矩阵，表示为：

$$
\begin{aligned}
\boldsymbol{R}_{y_p} &= \mathbb{E}[\boldsymbol{y}_p \boldsymbol{y}_p^H] \\
&= \sum_{i=1}^{K_A} \boldsymbol{A}_i \boldsymbol{h}_i \boldsymbol{h}_i^H \boldsymbol{A}_i^H + \sigma^2 \boldsymbol{I}_N. \tag{3}
\end{aligned}
$$

然而，基站（BS）事先并不确知哪些用户是真正活跃的 $K_A$ 个用户——检测过程中存在虚警和漏检的可能。因此，$\boldsymbol{R}_{y_p}$ 实际上需要通过估计获得：

$$
\hat{\boldsymbol{R}}_{y_p} = \frac{1}{N_F} \sum_{m=1}^{N_F} \boldsymbol{y}_m \boldsymbol{y}_m^H. \tag{4}
$$

即可以利用整帧信号来估计 $\boldsymbol{R}_{y_p}$。

$\boldsymbol{r}_{y_p,i}$ 是 $\boldsymbol{y}_p$ 与 $p_{i,p}$ 之间的互相关，可表示为：

$$
\boldsymbol{r}_{y_p,i} = \mathbb{E}[\boldsymbol{y}_p \, p_{i,p}] = \boldsymbol{A}_i \hat{\boldsymbol{h}}_i. \tag{5}
$$

显然，该项可由基站直接构造，因为基站同时知道 $\boldsymbol{A}_i$ 和 $\hat{\boldsymbol{h}}_i$。因此，$\boldsymbol{w}_i$ 为：

$$
\boldsymbol{w}_i = \hat{\boldsymbol{R}}_{y_p}^{-1} \boldsymbol{A}_i \hat{\boldsymbol{h}}_i. \tag{6}
$$

**非活跃用户信道估计带来的开销浪费**

由于本项目的实现对全部 $K$ 个潜在用户都执行了完整的MMSE信道估计（而非仅对真正活跃的 $K_A$ 个用户），对 $(K-K_A)$ 个非活跃用户的信道估计构成了一种计算资源的浪费，该部分额外开销可量化为：

$$
(K-K_A)\,C_e + 2N(K_A2-K_A)(N+L+N_p),
$$

其中主导项为 $(K-K_A)\,C_e$。这里 $C_e$ 表示对单个用户执行一次完整MMSE信道估计的复杂度，本文沿用文献 [1] 的记法，不对其做进一步展开，以保持与文献 [1] 复杂度对比口径的一致性。

### 1.2 与文献[1]五种UAI方案的复杂度对比

文献 [1] 给出了五种活跃用户识别（UAI）方案的复杂度，汇总如下：

| UAI方案 | 复杂度 | 阈值可控性 |
|---------|--------|------------|
| TB-UAI | $KC_e$ | 不可控 |
| EAE-UAI | $KC_e + N^3 + 2N\ln N + 3KL + 2K\ln K$ | 不可控 |
| SIC-UAIa | $(\bar{I}+1)KC_e + (\bar{I}+1)N^3 + 2N\ln N$ | 可控 |
| SIC-UAIb | $\bar{I}\left(KC_e + 2N(2N+L+N_p)\right)$ | 可控 |
| AME-UAI | $\bar{I}\left(KC_e + N^3 N_p^3\right)$ | 可控 |

其中 $\bar{I}$ 为迭代轮数。TB-UAI和EAE-UAI虽然复杂度较低，但**无法实现可控的检测错误率**（无法通过参数调节灵活权衡虚警率与漏检率）；SIC-UAIa/b与AME-UAI支持阈值可控，但代价是复杂度显著更高（均带有迭代因子 $\bar{I}$ 或更高阶的 $N^3$ 项）。

**本文两级UAD方案的复杂度**

本文方案的第一级（TB-UAD）直接采用 TB-UAI 的检测方式，对全部 $K$ 个潜在用户做一次性的阈值粗筛，复杂度为 $KC_e$；第二级（PD-UAD）仅对第一级筛出的 $K_A2$ 个候选用户做导频辅助的MMSE精细检测，每个候选用户的检测复杂度为 $N(N+L+N_p)$（计入复数运算，乘以系数2）。因此，本文方案的总复杂度为：

$$
KC_e + 2K_A2N(N+L+N_p).
$$

**与文献[1]五种方案的对比**

- 相比 TB-UAI、EAE-UAI（复杂度低但不可控）：本文方案在 $KC_e$ 基础上仅增加了 $2K_A2N(N+L+N_p)$ 这一项，且该项只对**第一级筛出的少数候选用户数 $K_A2$**（而非全部 $K$ 个用户）计算，额外开销有限，却换来了通过容错门限 $N_c$ 灵活调节虚警率/漏检率的能力。
- 相比 SIC-UAIa、SIC-UAIb、AME-UAI（可控但复杂度高）：本文方案**无需迭代轮数 $\bar{I}$**——SIC类方法需要逐用户迭代剥离（每轮迭代都重新计算一次 $KC_e$ 级别的开销），AME-UAI更带有 $N^3 N_p^3$ 的高阶项；本文方案的第二级检测是对 $K_A2$ 个候选用户的**一次性并行处理**，不存在迭代累积效应，复杂度显著低于这三种方案。

综上，本文提出的两级UAD方案在"检测错误率可控性"与"计算复杂度"之间取得了优于文献 [1] 五种方案的平衡点。

---

## 二、传统MMSE-SIC的误差传播分析

SIC类多用户检测算法存在一个固有问题：**一旦某一阶段的检测发生错误，该错误会对后续所有阶段的检测施加干扰**，这种现象称为误差传播（Error Propagation）。本节针对QPSK调制的MC-mGFMA系统，分析传统MMSE-SIC中误差传播的具体机制，以此论证引入可靠性排序（RO）与多候选反馈（MF）的必要性。

在第 $i$ 个检测阶段，消除前 $i-1$ 个阶段已检测符号的贡献后，残差信号可表示为：

$$
\boldsymbol{r}_i = \boldsymbol{y}_f - \sum_{k=1}^{i-1} \hat{\boldsymbol{h}}_k \hat{x}_{k,f}. \tag{7}
$$

经过MMSE检测后，判决变量 $z_{i,f}$ 可表示为：

$$
\begin{aligned}
z_{i,f} &= \boldsymbol{w}_i^H \boldsymbol{r}_i \\
&= \mu_i x_{i,f} + \sum_{k=1}^{i-1} \mu_{i,k} \Delta_k + \sum_{j=i+1}^{K} \mu_{i,j} x_{j,f} + \boldsymbol{w}_i^H \boldsymbol{n}_f, \tag{8}
\end{aligned}
$$

其中 $\Delta_k = x_{k,f} - \hat{x}_{k,f}$ 表示第 $k$ 阶段的消除误差（cancellation error）。为简化表达，$\mu_i = \boldsymbol{w}_i^H \hat{\boldsymbol{h}}_i$ 表示有效信道增益，$\mu_{i,j} = \boldsymbol{w}_i^H \hat{\boldsymbol{h}}_j$ 表示交叉信道系数。将式(8)中第三、四项合并记为有效噪声 $\tilde{n} = \sum_{j=i+1}^{K} \mu_{i,j} x_{j,f} + \boldsymbol{w}_i^H \boldsymbol{n}_f$，其方差为：

$$
Var[\tilde{n}] = \boldsymbol{w}_i^H \left( \sigma^2 \boldsymbol{I} + \sum_{j=i+1}^{K} \hat{\boldsymbol{h}}_j \hat{\boldsymbol{h}}_j^H \right) \boldsymbol{w}_i. \tag{9}
$$

对于QPSK调制系统，符号表示为 $\frac{1}{\sqrt{2}}[1+j,\,1-j,\,-1+j,\,-1-j]$，消除误差 $\Delta_k = x_{i,f} - \hat{x}_{i,f}$，其模平方 $|\Delta_k|^2$ 可表示为：

$$
|\Delta_k|^2 =
\begin{cases}
0, & \text{I、Q均正确检测，概率为 } (1-p_e^k)^2 \\
2, & \text{I或Q检测错误，概率为 } p_e^k(1-p_e^k) \\
4, & \text{I、Q均检测错误，概率为 } (p_e^k)^2
\end{cases}, \tag{10}
$$

其中 $p_e^k$ 表示第 $k$ 阶段QPSK的I或Q比特的检测错误概率。基于式(10)，$|\Delta_k|^2$ 的期望可求得：

$$
\mathbb{E}[|\Delta_k|^2] = 0 \cdot (1-p_e^k)^2 + 4 \cdot p_e^k(1-p_e^k) + 4 \cdot (p_e^k)^2 = 4p_e^k. \tag{11}
$$

需要注意的是，$p_e^k$ 是**比特级**的检测错误概率，而QPSK的MMSE-SIC检测是在**符号级**进行的，因此不同检测阶段之间的误差传播链对于QPSK系统而言更难分析。记 $p_e^{k(s)}$ 为第 $k$ 阶段的符号错误率（SER），可近似为：

$$
p_e^{k(s)} = 1 - (1-p_e^k)^2 \approx 2p_e^k. \tag{12}
$$

将式(12)代入式(11)，可得：

$$
\mathbb{E}[|\Delta_k|^2] \approx 2p_e^{k(s)}. \tag{13}
$$

将消除误差近似为噪声，并记 $\delta_k = \sum_{k=1}^{i-1} \mu_{i,k}\Delta_k$ 为前序各阶段误差的累积贡献，其方差为：

$$
Var[\delta_k] \approx \sum_{k=1}^{i-1} |\mu_{i,k}|^2 \, p_e^{k(s)}. \tag{14}
$$

基于式(8)，将后三项视为"干扰加噪声"，其总方差为：

$$
\sigma_n^2 = Var[\tilde{n}] + Var[\delta_k]. \tag{15}
$$

因此，第 $i$ 个检测阶段的SINR可表示为：

$$
SINR^i = \frac{P_i}{Var[\tilde{n}] + \sum_{k=1}^{i-1} |\mu_{i,k}|^2 \, p_e^{k(s)}}, \tag{16}
$$

其中 $P_i$ 为发射功率。相应地，第 $i$ 阶段检测符号的SER可表示为：

$$
p_e^{i(s)} = 2Q\left(\sqrt{SINR^i}\right). \tag{17}
$$

**核心结论**：将式(16)代入式(17)可以看出，前序阶段的SER $p_e^{k(s)}$ 会直接导致当前阶段 $i$ 的SER性能恶化——即前序检测错误会沿着SIC的检测链"传播"到后续所有阶段。这一现象表明，**任意顺序的贪心式SIC检测在误差传播面前是脆弱的**：一旦较前阶段判决出错，该错误会通过 $\delta_k$ 项持续放大后续阶段的有效噪声方差，造成误码率的连锁恶化。

这正是本文在传统MMSE-SIC基础上引入**可靠性排序（Reliability Ordering）**与**多候选反馈（Multiple Feedback）**两项改进的核心动机：
- **可靠性排序**通过优先检测当前最可靠（即 $SINR^i$ 最高、误判概率最低）的用户，从源头上降低 $p_e^{k(s)}$ 在检测链早期出现的概率，从根本上压低式(14)中 $Var[\delta_k]$ 的累积量；
- **多候选反馈**则针对那些即便排序靠后、判决仍落入不确定区域（高误判风险）的符号，通过保留多个候选并基于全局残差择优，避免单次错误判决直接注入 $\Delta_k$ 并沿链传播。

---

## 三、REMF/MMSE-SIC相对传统MMSE-SIC的额外复杂度分析

本节分析REMF/MMSE-SIC在传统MMSE-SIC基础上引入可靠性排序（RO）与多候选反馈（MF）后，**额外增加**的计算复杂度（而非REMF/MMSE-SIC的整体复杂度）。

### 3.1 可靠性排序（RO）引入的额外复杂度

每个用户的可靠度量基于其有效SINR计算：

$$
\gamma_{i,f} = \hat{\boldsymbol{h}}_i^H \boldsymbol{R}_i^{-1} \hat{\boldsymbol{h}}_i, \tag{18}
$$

$$
\begin{aligned}
L_{i,f} &= 4(1+\gamma_{i,f}) |z_{i,f}| \triangleq (1+\gamma_{i,f}) |z_{i,f}| \\
&= \left(1 - \hat{\boldsymbol{h}}_i^H \boldsymbol{R}_y^{-1} \hat{\boldsymbol{h}}_i\right)^{-1} |z_{i,f}|, \quad i \in \mathcal{K}_A,\ f \in N_F. \tag{19}
\end{aligned}
$$

计算第 $i$ 个用户的SINR（式18）的复杂度为 $\mathcal{O}(N^2+N)$；基于式(19)计算可靠度量及完成可靠性排序的复杂度为 $\mathcal{O}(1)$。因此，RO方法对**单个用户**引入的额外复杂度为 $\mathcal{O}(N^2+N+2)$，主导项为 $\mathcal{O}(N^2)$。考虑到系统中共有 $K_A$ 个活跃用户，RO引入的总额外复杂度为：

$$
\mathcal{O}(K_A N^2). \tag{20}
$$

### 3.2 多候选反馈（MF）引入的额外复杂度

假设用户 $i$ 的软判决落入星座图的不确定区域（即图中的阴影区域），该用户将生成 $S$ 个候选符号，其余 $K_A-i+1$ 个未检测用户则按照传统MMSE-SIC的硬判决方式继续处理。考虑最不利情形——即全部 $K_A$ 个用户均落入不确定区域、均需做软判决并生成候选——单个用户完成符号判决的复杂度为 $\mathcal{O}(N)$，其干扰消除（从残差信号中减去该候选的贡献）复杂度同样为 $\mathcal{O}(N)$。因此，多候选反馈机制引入的总额外复杂度为：

$$
\mathcal{O}(2K_A S N). \tag{21}
$$

需要说明的是，式(21)只考虑了最不利情形，即所有用户均不可靠；实际复杂度取决于落入不确定区域的用户数量，通常远低于该上界。

### 3.3 整合：单符号到整帧的总额外复杂度

由于SIC检测是在符号级（symbol level）上进行的，将式(20)与式(21)在整帧 $N_F$ 个数据符号上累加，可得REMF/MMSE-SIC相对传统MMSE-SIC引入的总额外复杂度为：

$$
\mathcal{O}\left(2K_A S N N_F + K_A N_F N^2\right). \tag{22}
$$

### 3.4 结论

在采用突发短包传输（burst short packet transmission）的mGFMA系统中，尽管活跃用户数 $K_A$ 具有高度动态性，但 $K_A N_F$ 在实际系统中仍是一个有限的数值。因此，可靠性排序与多候选反馈机制所引入的额外复杂度（式22）是可接受的，不会对系统的实时处理能力构成实质性瓶颈。

---

## 参考文献

[1] 见主README"参考文献"中对应条目（基于MMSE的UAD算法对比基准）。