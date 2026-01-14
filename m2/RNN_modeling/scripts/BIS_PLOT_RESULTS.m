function BIS_PLOT_RESULTS(csv_path)
% BIS_PLOT_RESULTS
% Read bistability CSV and plot heatmaps for fSp and fP over (nhA, wha)

    if nargin < 1 || isempty(csv_path)
        scriptDir = fileparts(mfilename('fullpath'));
        projectDir = fileparts(scriptDir);
        csv_path = fullfile(projectDir, 'results', 'results_HA_bistability.csv');
    end
    if ~exist(csv_path, 'file')
        error('CSV not found: %s', csv_path);
    end

    T = readtable(csv_path);

    fontAxis = 20;
    fontTitle = 22;

    nhA_vals = unique(T.nhA)';
    wha_vals = unique(T.wha)';
    [Nh, Nw] = deal(numel(nhA_vals), numel(wha_vals));

    function Mtx = grid(metric)
        Mtx = nan(Nh, Nw);
        for a = 1:Nh
            for b = 1:Nw
                mask = (T.nhA == nhA_vals(a)) & (T.wha == wha_vals(b));
                vals = T.(metric)(mask);
                if ~isempty(vals)
                    Mtx(a, b) = mean(vals);
                end
            end
        end
    end

    M_fSp = grid('f_spont');
    M_fP = grid('f_persistent');
    M_persistent = grid('persistent_detected');
    M_saturated = (M_fP > 100.0);

    % Plot spontaneous frequency (fSp)
    figure;
    imagesc(wha_vals, nhA_vals, M_fSp);
    set(gca, 'YDir', 'normal', 'FontSize', fontAxis);
    xlabel('w_{hA}','FontSize',fontAxis); ylabel('n_{hA}','FontSize',fontAxis);
    title('Spontaneous Frequency (fSp, Hz)','FontSize',fontTitle);
    cbar = colorbar; cbar.FontSize = fontAxis;

    % Plot persistent frequency (fP)
    figure;
    imagesc(wha_vals, nhA_vals, M_fP);
    set(gca, 'YDir', 'normal', 'FontSize', fontAxis);
    xlabel('w_{hA}','FontSize',fontAxis); ylabel('n_{hA}','FontSize',fontAxis);
    title('Persistent Frequency (fP, Hz)','FontSize',fontTitle);
    cbar = colorbar; cbar.FontSize = fontAxis;

    % Plot persistent detection (binary: 0 or 1)
    figure;
    imagesc(wha_vals, nhA_vals, M_persistent, [0, 1]);
    set(gca, 'YDir', 'normal', 'FontSize', fontAxis);
    xlabel('w_{hA}','FontSize',fontAxis); ylabel('n_{hA}','FontSize',fontAxis);
    title('Persistent Activity Detected (fP > fSp + 5Hz)','FontSize',fontTitle);
    
    colormap([0.9 0.9 0.9; 0.8 0.0 0.0]); % Gray = no persistence, Red = persistent
    cbar = colorbar;
    cbar.FontSize = fontAxis;
    cbar.Ticks = [0.25, 0.75];
    cbar.TickLabels = {'No persistence', 'Persistent'};

    % Plot saturated detection (binary: 0 or 1)
    figure;
    imagesc(wha_vals, nhA_vals, M_saturated, [0, 1]);
    set(gca, 'YDir', 'normal', 'FontSize', fontAxis);
    xlabel('w_{hA}','FontSize',fontAxis); ylabel('n_{hA}','FontSize',fontAxis);
    title('Saturated Activity (fP > 100 Hz)','FontSize',fontTitle);
    
    colormap([0.9 0.9 0.9; 0.5 0.0 0.7]); % Gray = not saturated, Violet = saturated
    cbar = colorbar;
    cbar.FontSize = fontAxis;
    cbar.Ticks = [0.25, 0.75];
    cbar.TickLabels = {'Not saturated', 'Saturated'};

end
