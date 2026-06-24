function s = quantize_symbol(z, mod_order)
% =========================================================
% quantize_symbol.m — 软判决值量化到最近的QPSK星座点
%
% 输入: z (复数软判决值), mod_order (调制阶数，目前仅支持4=QPSK)
% 输出: s (量化后的星座符号，单位平均功率)
% =========================================================

if mod_order ~= 4
    error('quantize_symbol目前仅支持QPSK (mod_order=4)');
end

constellation = [ sqrt(2)/2+1j*sqrt(2)/2, -sqrt(2)/2+1j*sqrt(2)/2, ...
                   sqrt(2)/2-1j*sqrt(2)/2, -sqrt(2)/2-1j*sqrt(2)/2 ];

[~, idx] = min(abs(z - constellation));
s = constellation(idx);

end
