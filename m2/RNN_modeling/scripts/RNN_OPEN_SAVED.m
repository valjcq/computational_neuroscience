%% ===============================================================
%  RNN_OPEN_SAVED.m
%  Open and visualize saved RNN model observations
%  ===============================================================
clear; clc;

% --- Load saved data ---
load('RNN_BATCH_results_1-2.5_0.1_5.mat'); % Assumes the batch results are saved in this file
fprintf('Loaded saved batch results.\n');

% --- Extract info ---
list_param_names = fieldnames(MapStruct{1}{1});
n_params = length(list_param_names);

n_IFF = length(list_IFF);
n_rho_EI = length(list_rho_EI);

% --- Rebuild MapArr ---
MapArr = struct();
for X = 1:n_params
    param_name = list_param_names{X};
    MapArr.(param_name) = zeros(n_IFF, n_rho_EI); % same shape as during save
end

for k1 = 1:n_IFF
    for k2 = 1:n_rho_EI
        for X = 1:n_params
            param_name = list_param_names{X};
            MapArr.(param_name)(k1, k2) = MapStruct{k1}{k2}.(param_name);
        end
    end
end

% --- Plotting parameters ---
fontsize_labels = 20; % size for xlabel, ylabel, title
fontsize_ticks  = 18; % size for tick labels

% --- Plot all maps ---
for X = 1:n_params
    param_name = list_param_names{X};
    figure;
    imagesc(list_rho_EI, list_IFF, MapArr.(param_name));
    set(gca, 'YDir', 'normal');
    
    xlabel('\rho_{EI}', 'FontSize', fontsize_labels);
    ylabel('I_{FF} (\muA/cm^2)', 'FontSize', fontsize_labels);
    title(param_name, 'Interpreter', 'none', 'FontSize', fontsize_labels);
    
    colorbar;
    
    % Increase tick labels
    set(gca, 'FontSize', fontsize_ticks);
end
