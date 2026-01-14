% Production of a molecule
clear all
x = 1000;
hold on;
k = 10;
for i = 1:100
    x = x + k
    plot(i, x, 'o', 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'black');
end
hold off;

xlabel('Time');
ylabel('Number of molecules');
title('Number of molecules over time');

figure;
% Decay of a molecule
clear all
x = 1000;
hold on;
k = 10;
for i = 1:100
    x = x - 0.1 * x
    plot(i, x, 'o', 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'black');
end
