function [A25, GroupMap] = Eightdesigndomains(x)
%% Maps 8 discrete design indices into 25-bar area vector
global D

g_idx = {1,2:5,6:9,10:11,12:13,14:17,18:21,22:25};
A25 = zeros(25,1);      % full 25-bar vector
GroupMap = zeros(25,1);  % map each bar to its group

for g = 1:8
    % ensure index is within bounds
    idx = max(1,min(length(D.AV), round(x(g))));
    % assign the same area to all bars in this group
    A25(g_idx{g}) = D.AV(idx);
    GroupMap(g_idx{g}) = g;
end
end
