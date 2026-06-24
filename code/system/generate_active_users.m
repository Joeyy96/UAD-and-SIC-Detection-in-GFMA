function [KA, I_index] = generate_active_users(cfg)
% =========================================================
% generate_active_users.m — 生成活跃用户集合
%
% 活跃用户数 KA 服从二项分布 B(K, Pa)，强制 KA >= 1（避免空集仿真）
% 输出:
%   KA      - 本次仿真激活的用户数
%   I_index - (KA x 1) 活跃用户索引，已排序
% =========================================================

K  = cfg.K;
Pa = cfg.Pa;

KA = binornd(K, Pa, 1, 1);
while KA == 0
    KA = binornd(K, Pa, 1, 1);
end

I_index = randperm(K, KA)';
I_index = sort(I_index);

end
