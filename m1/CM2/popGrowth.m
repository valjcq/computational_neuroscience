pop = 100;
values = zeros(1, 50); % Preallocate array for performance
hold on; % Keep the current plot
for j = 1:50
    pop = pop * 1.1;
    values(j) = pop; % Store the value of i at each iteration
    color = rand(1, 3); % Generate a random color
    plot(j, pop, 'o', 'MarkerFaceColor', color); % Plot with the random color
end
hold off; % Release the plot hold
xlabel('Iteration');
ylabel('Value of i');
title('Value of i over iterations');